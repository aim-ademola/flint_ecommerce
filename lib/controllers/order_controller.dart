import 'dart:convert';
import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/order_model.dart';
import 'package:flint_commerce_starter/mail/order_status_mail.dart';

class OrderController extends Controller {
  Future<Response> index() async {
    final list = await Order().all();
    return res.json({
      'status': 'success',
      'data': list.map((o) => o.toMap()).toList(),
    });
  }

  Future<Response> update() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Order ID required.'});
      }

      final order = await Order().find(id);
      if (order == null) {
        return res.status(404).json({'status': 'error', 'message': 'Order not found.'});
      }

      final oldPaymentStatus = order.paymentStatus;
      final oldFulfillmentStatus = order.fulfillmentStatus;

      final body = await req.json();
      final updates = <String, dynamic>{};

      if (body['status'] != null) updates['status'] = body['status'].toString();
      if (body['paymentStatus'] != null) updates['payment_status'] = body['paymentStatus'].toString();
      if (body['fulfillmentStatus'] != null) updates['fulfillment_status'] = body['fulfillmentStatus'].toString();
      if (body['shippingAddress'] != null) updates['shipping_address'] = body['shippingAddress'].toString().trim();

      await order.update(data: updates);
      final updated = await Order().find(id);

      if (updated != null) {
        final paymentStatusChanged = updated.paymentStatus != oldPaymentStatus;
        final fulfillmentStatusChanged = updated.fulfillmentStatus != oldFulfillmentStatus;

        if (paymentStatusChanged || fulfillmentStatusChanged) {
          _sendNotificationEmail(updated);
        }
      }

      return res.json({
        'status': 'success',
        'message': 'Order updated.',
        'data': updated?.toMap(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  void _sendNotificationEmail(Order order) {
    try {
      final customerEmail = order.customerEmail;
      if (customerEmail.isEmpty) {
        Log.warning('Cannot send order status update email: Customer email is empty.');
        return;
      }

      String statusTitle = 'Order Updated';
      String statusDescription = 'Your order status has been updated.';

      final isPaid = order.paymentStatus == 'paid';
      final isDelivered = order.fulfillmentStatus == 'delivered';

      if (isPaid && isDelivered) {
        statusTitle = 'Order Paid & Shipped 📦';
        statusDescription = 'Great news! Your payment has been confirmed, and your package is on its way to your shipping address.';
      } else if (isPaid) {
        statusTitle = 'Payment Confirmed ✓';
        statusDescription = 'Thank you for your payment! We have successfully processed your payment, and our team is preparing your package for shipment.';
      } else if (isDelivered) {
        statusTitle = 'Order Shipped 📦';
        statusDescription = 'Your package is on its way! It has been handed over to the carrier and is headed to your shipping address.';
      }

      final mailData = {
        'customerName': order.customerName,
        'statusTitle': statusTitle,
        'statusDescription': statusDescription,
        'orderNumber': order.number,
        'fulfillmentStatus': order.fulfillmentStatus.toUpperCase(),
        'paymentStatus': order.paymentStatus.toUpperCase(),
        'orderTotal': order.total.toStringAsFixed(2),
      };

      final email = OrderStatusMail(
        customerEmail: customerEmail,
        mailData: mailData,
      );

      email.send().then((_) {
        Log.info('📧 Status update email successfully sent to $customerEmail');
      }).catchError((err) {
        Log.warning('📧 [MOCK EMAIL LOGGER] Could not send SMTP email due to configuration: $err');
        Log.info('---------------- MOCK EMAIL SENT ----------------');
        Log.info('To: $customerEmail');
        Log.info('Subject: Aura Luxe Order Details Update - #${order.number}');
        Log.info('Body Summary: Status: $statusTitle. Total: \$${order.total.toStringAsFixed(2)}');
        Log.info('--------------------------------------------------');
      });
    } catch (e) {
      Log.warning('Failed to dispatch status email: $e');
    }
  }

  Future<Response> destroy() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Order ID required.'});
      }

      final order = await Order().find(id);
      if (order == null) {
        return res.status(404).json({'status': 'error', 'message': 'Order not found.'});
      }

      await order.delete();
      return res.json({'status': 'success', 'message': 'Order deleted.'});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> downloadInvoice() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Order ID required.'});
      }

      final order = await Order().find(id);
      if (order == null) {
        return res.status(404).json({'status': 'error', 'message': 'Order not found.'});
      }

      final html = _generateInvoiceHtml(order);

      return res
          .header('Content-Type', 'text/html; charset=utf-8')
          .send(html);
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  String _generateInvoiceHtml(Order order) {
    final List<dynamic> itemsList = order.items is List
        ? order.items
        : (order.items is String ? jsonDecode(order.items) : []);

    final subtotal = order.total + order.discount;

    final rows = itemsList.map((item) {
      final name = item['name'] ?? 'Item';
      final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
      final qty = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
      final itemTotal = price * qty;
      return '''
        <tr>
          <td style="padding: 12px; border-bottom: 1px solid #e2e8f0; font-size: 14px; color: #0f172a;">$name</td>
          <td style="padding: 12px; border-bottom: 1px solid #e2e8f0; font-size: 14px; color: #334155; text-align: right;">\$${price.toStringAsFixed(2)}</td>
          <td style="padding: 12px; border-bottom: 1px solid #e2e8f0; font-size: 14px; color: #334155; text-align: center;">$qty</td>
          <td style="padding: 12px; border-bottom: 1px solid #e2e8f0; font-size: 14px; color: #0f172a; text-align: right; font-weight: 600;">\$${itemTotal.toStringAsFixed(2)}</td>
        </tr>
      ''';
    }).join('\\n');

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Invoice #${order.number}</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
      color: #334155;
      background-color: #f8fafc;
      margin: 0;
      padding: 40px 20px;
    }
    .invoice-card {
      max-width: 800px;
      margin: 0 auto;
      background: #ffffff;
      padding: 40px;
      border-radius: 16px;
      border: 1px solid #e2e8f0;
      box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
    }
    .header {
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      border-bottom: 2px solid #f1f5f9;
      padding-bottom: 30px;
      margin-bottom: 30px;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 800;
      letter-spacing: 0.05em;
      color: #0f172a;
    }
    .header p {
      margin: 5px 0 0 0;
      font-size: 14px;
      color: #64748b;
    }
    .meta-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 30px;
      margin-bottom: 40px;
    }
    .meta-box h3 {
      margin: 0 0 10px 0;
      font-size: 13px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.05em;
      color: #64748b;
    }
    .meta-box p {
      margin: 0;
      font-size: 14px;
      line-height: 1.5;
      color: #0f172a;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 30px;
    }
    th {
      background-color: #f8fafc;
      padding: 12px;
      font-size: 12px;
      font-weight: 700;
      text-transform: uppercase;
      letter-spacing: 0.05em;
      color: #64748b;
      border-bottom: 2px solid #e2e8f0;
    }
    .summary-box {
      width: 300px;
      margin-left: auto;
      border-top: 2px solid #e2e8f0;
      padding-top: 15px;
    }
    .summary-row {
      display: flex;
      justify-content: space-between;
      padding: 8px 0;
      font-size: 14px;
    }
    .summary-row.total {
      font-size: 16px;
      font-weight: 700;
      color: #0f172a;
      border-top: 1px solid #f1f5f9;
      margin-top: 8px;
      padding-top: 12px;
    }
    .btn-print {
      display: block;
      width: 150px;
      margin: 30px auto 0 auto;
      padding: 10px 20px;
      background-color: #4f46e5;
      color: #ffffff;
      text-align: center;
      font-weight: 700;
      border-radius: 8px;
      text-decoration: none;
      font-size: 14px;
    }
    @media print {
      body {
        background-color: #ffffff;
        padding: 0;
      }
      .invoice-card {
        border: none;
        box-shadow: none;
        padding: 0;
      }
      .btn-print {
        display: none;
      }
    }
  </style>
</head>
<body>
  <div class="invoice-card">
    <div class="header">
      <div>
        <h1>AURA LUXE</h1>
        <p>Curated Lifestyle Essentials</p>
      </div>
      <div style="text-align: right;">
        <h2 style="margin: 0; font-size: 20px; color: #0f172a;">INVOICE</h2>
        <p style="margin: 5px 0 0 0; font-size: 14px; font-weight: 600; color: #4f46e5;">#\${order.number}</p>
      </div>
    </div>
    
    <div class="meta-grid">
      <div class="meta-box">
        <h3>Billed To</h3>
        <p><strong>\${order.customerName}</strong><br>
        \${order.customerEmail}</p>
      </div>
      <div class="meta-box" style="text-align: right;">
        <h3>Shipping Address</h3>
        <p>\${order.shippingAddress.isNotEmpty ? order.shippingAddress : 'Standard Delivery'}</p>
      </div>
    </div>
    
    <table>
      <thead>
        <tr>
          <th style="text-align: left;">Product Name</th>
          <th style="text-align: right; width: 120px;">Price</th>
          <th style="text-align: center; width: 80px;">Qty</th>
          <th style="text-align: right; width: 120px;">Total</th>
        </tr>
      </thead>
      <tbody>
        $rows
      </tbody>
    </table>
    
    <div class="summary-box">
      <div class="summary-row">
        <span>Subtotal</span>
        <span>\$${subtotal.toStringAsFixed(2)}</span>
      </div>
      <div class="summary-row" style="color: #ef4444;">
        <span>Discount Applied</span>
        <span>- \$${order.discount.toStringAsFixed(2)}</span>
      </div>
      <div class="summary-row total">
        <span>Grand Total Paid</span>
        <span>\$${order.total.toStringAsFixed(2)}</span>
      </div>
    </div>
    
    <a href="#" onclick="window.print(); return false;" class="btn-print">Print Invoice</a>
  </div>
</body>
</html>
    ''';
  }
}
