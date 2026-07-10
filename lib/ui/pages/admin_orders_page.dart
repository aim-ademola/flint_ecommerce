import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
import 'package:web/web.dart' as web;
import 'dart:convert';
import 'dart:js_interop';

class AdminOrdersPage extends StatefulComponent {
  AdminOrdersPage(this._props) {
    _orders = ResourceController<Map<String, dynamic>>(
      initialData: {'orders': _props['orders'] ?? []},
      loader: () async {
        final res = await CommerceApiClient.adminOrders();
        return {'orders': res['data'] ?? []};
      },
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _orders;

  String? deletingId;
  String statusMessage = '';
  bool statusSuccess = false;
  Map<String, String>? selectedOrder;

  @override
  void didMount() {
    _orders.refresh(silent: true);
  }

  @override
  void willUnmount() {
    _orders.dispose();
  }

  Future<void> handleUpdateStatus(String id, String field, String value) async {
    try {
      final res = await CommerceApiClient.updateOrder(id, {field: value});
      final updatedOrder = res['data'];
      setState(() {
        statusMessage = 'Order status updated successfully.';
        statusSuccess = true;
        if (selectedOrder != null &&
            selectedOrder!['id'] == id &&
            updatedOrder is Map) {
          selectedOrder = {
            for (final entry in updatedOrder.entries)
              entry.key.toString(): entry.value?.toString() ?? '',
          };
        }
      });
      _orders.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to update order: ${e.toString()}';
        statusSuccess = false;
      });
    }
  }

  Future<void> handleDelete(String id) async {
    try {
      await CommerceApiClient.deleteOrder(id);
      setState(() {
        statusMessage = 'Order deleted successfully.';
        statusSuccess = true;
        deletingId = null;
      });
      _orders.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to delete order: ${e.toString()}';
        statusSuccess = false;
        deletingId = null;
      });
    }
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_orders, (snapshot) {
      final list = _mapList(snapshot.data?['orders'] ?? _props['orders']);
      return Container(
        props: const {'role': 'main'},
        dartStyle: const DartStyle(
          minHeight: '100vh',
          display: Display.grid,
          gridTemplateColumns: '280px minmax(0, 1fr)',
          background: '#f6f7f9',
          color: '#111827',
        ),
        children: [
          _sidebar(),
          _content(list, snapshot.isLoading),
          _orderDetailModal(),
        ],
      );
    });
  }

  View _sidebar() {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('24px'),
        background: 'linear-gradient(180deg, #1e1b4b, #0f172a)',
        borderRight: Border.all(color: 'rgba(255, 255, 255, 0.08)'),
        color: Colors.white,
        display: Display.flex,
        flexDirection: FlexDirection.column,
        gap: '28px',
      ),
      children: [
        Row(
          dartStyle:
              const DartStyle(gap: '12px', alignItems: AlignItems.center),
          children: [
            Container(
              dartStyle: const DartStyle(
                width: '32px',
                height: '32px',
                radius: '10px',
                background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                shadow: '0 4px 12px rgba(99, 102, 241, 0.3)',
              ),
            ),
            Text.strong('Aura Luxe',
                dartStyle: const DartStyle(
                    color: Colors.white,
                    fontSize: '16px',
                    letterSpacing: '-0.02em')),
          ],
        ),
        Column(
          children: [
            _sidebarLink('Dashboard', '/admin'),
            _sidebarLink('Products', '/admin/products'),
            _sidebarLink('Categories', '/admin/categories'),
            _sidebarLink('Blogs', '/admin/blogs'),
            _sidebarLink('Orders', '/admin/orders'),
            _sidebarLink('Users', '/admin/users'),
            _sidebarLink('Coupons', '/admin/coupons'),
            _sidebarLink('Inbox', '/admin/chat'),
          ],
        ),
        Container(dartStyle: const DartStyle(flex: 1)),
        Link(
          href: '/store',
          child: 'Storefront ↗',
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.center,
            alignItems: AlignItems.center,
            height: '42px',
            radius: '10px',
            background: 'rgba(255, 255, 255, 0.03)',
            border: Border.all(color: 'rgba(255, 255, 255, 0.08)'),
            color: '#94a3b8',
            fontSize: '13px',
            fontWeight: 600,
            textDecoration: TextDecorationStyle.none,
            transition: 'all 0.2s ease',
            hover: DartStyle(
              background: 'rgba(255, 255, 255, 0.08)',
              color: Colors.white,
              border: Border.all(color: 'rgba(255, 255, 255, 0.15)'),
            ),
          ),
        ),
      ],
    );
  }

  View _sidebarLink(String label, String route) {
    final isActive = label == 'Orders';
    return Link(
      href: route,
      child: label,
      dartStyle: DartStyle(
        display: Display.block,
        margin: const EdgeInsets.only(bottom: '6px'),
        padding:
            const EdgeInsets.symmetric(horizontal: '16px', vertical: '12px'),
        radius: '10px',
        background: isActive
            ? 'linear-gradient(90deg, rgba(99, 102, 241, 0.12), rgba(99, 102, 241, 0.02))'
            : 'transparent',
        color: isActive ? '#a5b4fc' : '#94a3b8',
        fontWeight: isActive ? 700 : 500,
        fontSize: '14px',
        textDecoration: TextDecorationStyle.none,
        borderLeft: isActive
            ? const Border(width: 3, color: '#6366f1')
            : const Border(width: 0, color: Colors.transparent),
        transition: 'all 0.2s ease',
        hover: DartStyle(
          background: 'rgba(255, 255, 255, 0.04)',
          color: Colors.white,
        ),
      ),
    );
  }

  View _content(List<Map<String, String>> list, bool loading) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('28px'),
        display: Display.grid,
        gap: '22px',
      ),
      children: [
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
          ),
          children: [
            Column(
              children: [
                Text.p(
                  'Operator Workspace',
                  dartStyle: const DartStyle(
                      margin: EdgeInsets.all(0),
                      color: '#6b7280',
                      fontWeight: 800),
                ),
                Text.h1(
                  'Customer Orders',
                  dartStyle: const DartStyle(
                      margin: EdgeInsets.only(top: '6px'),
                      fontSize: '34px',
                      lineHeight: 1.1),
                ),
              ],
            ),
            if (loading)
              Text.span(
                'Refreshing...',
                dartStyle: const DartStyle(color: '#94a3b8', fontSize: '13px'),
              ),
          ],
        ),
        if (statusMessage.isNotEmpty)
          Container(
            dartStyle: DartStyle(
              padding: const EdgeInsets.symmetric(
                  horizontal: '16px', vertical: '12px'),
              radius: '12px',
              background: statusSuccess ? '#ecfdf5' : '#fef2f2',
              border: Border.all(color: statusSuccess ? '#a7f3d0' : '#fecaca'),
            ),
            children: [
              Text.p(
                statusMessage,
                dartStyle: DartStyle(
                  fontSize: '14px',
                  color: statusSuccess ? '#065f46' : '#991b1b',
                  margin: EdgeInsets.all(0),
                ),
              ),
            ],
          ),
        _ordersTablePanel(list),
      ],
    );
  }

  View _ordersTablePanel(List<Map<String, String>> list) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        if (list.isEmpty)
          Text.p('No orders found.',
              dartStyle: const DartStyle(color: '#6b7280'))
        else
          DataTable(
            columns: const [
              TableColumn(key: 'number', label: 'Order #'),
              TableColumn(key: 'customer', label: 'Customer'),
              TableColumn(key: 'total', label: 'Total'),
              TableColumn(key: 'payment', label: 'Payment'),
              TableColumn(key: 'fulfillment', label: 'Fulfillment'),
              TableColumn(key: 'actions', label: 'Manage / Actions'),
            ],
            rows: [
              for (final o in list)
                TableRowData(
                  key: o['id'],
                  cells: {
                    'number': Button(
                      child: o['number'] ?? '—',
                      variant: ButtonVariant.ghost,
                      tone: Tone.neutral,
                      onPressed: (_) {
                        setState(() {
                          selectedOrder = o;
                        });
                      },
                      dartStyle: const DartStyle(
                        padding: EdgeInsets.all(0),
                        fontWeight: 700,
                        textDecoration: TextDecorationStyle.underline,
                        height: 'auto',
                        color: '#4f46e5',
                      ),
                    ),
                    'customer': Column(
                      dartStyle: const DartStyle(alignItems: AlignItems.start),
                      children: [
                        Text.strong(o['customer_name'] ?? '—',
                            dartStyle: const DartStyle(fontSize: '14px')),
                        Text.p(o['customer_email'] ?? '',
                            dartStyle: const DartStyle(
                                fontSize: '12px',
                                color: '#64748b',
                                margin: EdgeInsets.all(0))),
                      ],
                    ),
                    'total': '\$${o['total'] ?? '0.00'}',
                    'payment': StatusBadge(
                      label: o['payment_status'] ?? o['status'] ?? '',
                      tone: _statusTone(o['payment_status'] ?? o['status']),
                    ),
                    'fulfillment': StatusBadge(
                      label: o['fulfillment_status'] ?? 'unfulfilled',
                      tone: _statusTone(o['fulfillment_status']),
                    ),
                    'actions': Row(
                      dartStyle: const DartStyle(gap: '6px'),
                      children: [
                        if (deletingId == o['id']) ...[
                          Button(
                            child: 'Confirm Delete',
                            onPressed: (_) => handleDelete(o['id'] ?? ''),
                            variant: ButtonVariant.solid,
                            tone: Tone.danger,
                            dartStyle: const DartStyle(
                                fontSize: '12px',
                                padding: EdgeInsets.all('4px')),
                          ),
                          Button(
                            child: 'Cancel',
                            onPressed: (_) => setState(() => deletingId = null),
                            variant: ButtonVariant.ghost,
                            tone: Tone.neutral,
                            dartStyle: const DartStyle(
                                fontSize: '12px',
                                padding: EdgeInsets.all('4px')),
                          ),
                        ] else ...[
                          if (o['payment_status'] != 'paid')
                            Button(
                              child: 'Mark Paid',
                              onPressed: (_) => handleUpdateStatus(
                                  o['id'] ?? '', 'paymentStatus', 'paid'),
                              variant: ButtonVariant.ghost,
                              tone: Tone.success,
                              dartStyle: const DartStyle(
                                  fontSize: '12px',
                                  padding: EdgeInsets.all('4px')),
                            ),
                          if (o['fulfillment_status'] == 'unfulfilled')
                            Button(
                              child: 'Ship Order',
                              onPressed: (_) => handleUpdateStatus(
                                  o['id'] ?? '',
                                  'fulfillmentStatus',
                                  'delivered'),
                              variant: ButtonVariant.ghost,
                              tone: Tone.info,
                              dartStyle: const DartStyle(
                                  fontSize: '12px',
                                  padding: EdgeInsets.all('4px')),
                            ),
                          Button(
                            child: 'Cancel',
                            onPressed: (_) =>
                                setState(() => deletingId = o['id']),
                            variant: ButtonVariant.ghost,
                            tone: Tone.danger,
                            dartStyle: const DartStyle(
                                fontSize: '12px',
                                padding: EdgeInsets.all('4px')),
                          ),
                        ],
                      ],
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }

  Tone _statusTone(String? status) {
    return switch (status) {
      'active' || 'paid' || 'packed' || 'delivered' => Tone.success,
      'pending' || 'draft' || 'unfulfilled' || 'unpaid' => Tone.warning,
      'refunded' || 'returned' || 'cancelled' => Tone.danger,
      _ => Tone.neutral,
    };
  }

  List<Map<String, String>> _mapList(Object? raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((item) {
        return {
          for (final entry in item.entries) entry.key.toString(): entry.value?.toString() ?? '',
        };
      }).toList();
    }
    return const [];
  }

  List<Map<String, dynamic>> _parseItems(String? rawItemsJson) {
    if (rawItemsJson == null || rawItemsJson.isEmpty) return [];
    try {
      final decoded = jsonDecode(rawItemsJson);
      if (decoded is List) {
        return decoded.map((item) {
          if (item is Map) {
            return item.map((key, value) => MapEntry(key.toString(), value));
          }
          return const <String, dynamic>{};
        }).toList();
      }
    } catch (e) {
      // Fallback
    }
    return [];
  }

  double _calculateItemsSubtotal(List<Map<String, dynamic>> items) {
    return items.fold<double>(0.0, (sum, item) {
      final price = double.tryParse(item['price']?.toString() ?? '') ?? 0.0;
      final qty = int.tryParse(item['quantity']?.toString() ?? '') ?? 1;
      return sum + (price * qty);
    });
  }

  View _summaryRow(String label, String value, {bool isBold = false, String color = '#0f172a'}) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.symmetric(vertical: '6px'),
        display: Display.flex,
        justifyContent: JustifyContent.between,
      ),
      children: [
        Text.span(label, dartStyle: DartStyle(fontSize: '13px', color: '#4b5563', fontWeight: isBold ? 800 : 400)),
        Text.span(value, dartStyle: DartStyle(fontSize: isBold ? '15px' : '13px', color: color, fontWeight: 800)),
      ],
    );
  }

  void printInvoice(Map<String, String> order) {
    final items = _parseItems(order['items']);
    var itemsHtml = '';
    for (final item in items) {
      final name = item['name'] ?? '';
      final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0;
      final qty = int.tryParse(item['quantity']?.toString() ?? '1') ?? 1;
      final total = price * qty;
      itemsHtml += '''
        <tr>
          <td style="padding: 10px; border-bottom: 1px solid #e2e8f0;">$name</td>
          <td style="padding: 10px; border-bottom: 1px solid #e2e8f0; text-align: center;">$qty</td>
          <td style="padding: 10px; border-bottom: 1px solid #e2e8f0; text-align: right;">\$${price.toStringAsFixed(2)}</td>
          <td style="padding: 10px; border-bottom: 1px solid #e2e8f0; text-align: right;">\$${total.toStringAsFixed(2)}</td>
        </tr>
      ''';
    }

    final totalVal = double.tryParse(order['total']?.toString() ?? '0') ?? 0.0;
    final discount = double.tryParse(order['discount']?.toString() ?? '0') ?? 0.0;
    final subtotal = totalVal + discount;

    final htmlContent = '''
      <html>
      <head>
        <title>Invoice - ${order['number']}</title>
        <style>
          body { font-family: sans-serif; color: #1e293b; padding: 40px; }
          .header { display: flex; justify-content: space-between; border-bottom: 2px solid #e2e8f0; padding-bottom: 20px; margin-bottom: 30px; }
          .title { font-size: 24px; font-weight: bold; color: #4f46e5; }
          .meta { text-align: right; }
          .grid { display: flex; justify-content: space-between; margin-bottom: 30px; }
          .col { width: 48%; }
          table { width: 100%; border-collapse: collapse; margin-bottom: 30px; }
          th { background: #f8fafc; padding: 10px; border-bottom: 2px solid #e2e8f0; text-align: left; }
          .summary { text-align: right; }
          .summary table { width: 250px; margin-left: auto; }
          .summary td { padding: 6px 0; }
          .footer { text-align: center; color: #94a3b8; font-size: 12px; margin-top: 50px; border-top: 1px solid #e2e8f0; padding-top: 20px; }
        </style>
      </head>
      <body>
        <div class="header">
          <div>
            <div class="title">AURA LUXE</div>
            <div>Curated Lifestyle Essentials</div>
          </div>
          <div class="meta">
            <div><strong>INVOICE</strong></div>
            <div>Order #: ${order['number']}</div>
            <div>Date: ${order['created_at']?.split('T').first ?? 'Today'}</div>
          </div>
        </div>
        <div class="grid">
          <div class="col">
            <strong>Billed To:</strong><br>
            ${order['customer_name']}<br>
            ${order['customer_email']}
          </div>
          <div class="col">
            <strong>Shipping Address:</strong><br>
            ${order['shipping_address']}
          </div>
        </div>
        <table>
          <thead>
            <tr>
              <th>Item Description</th>
              <th style="text-align: center;">Qty</th>
              <th style="text-align: right;">Unit Price</th>
              <th style="text-align: right;">Amount</th>
            </tr>
          </thead>
          <tbody>
            $itemsHtml
          </tbody>
        </table>
        <div class="summary">
          <table>
            <tr>
              <td>Subtotal:</td>
              <td>\$${subtotal.toStringAsFixed(2)}</td>
            </tr>
            <tr>
              <td>Discount:</td>
              <td>-\$${discount.toStringAsFixed(2)}</td>
            </tr>
            <tr style="font-weight: bold; font-size: 16px;">
              <td style="border-top: 2px solid #cbd5e1; padding-top: 10px;">Total:</td>
              <td style="border-top: 2px solid #cbd5e1; padding-top: 10px;">\$${totalVal.toStringAsFixed(2)}</td>
            </tr>
          </table>
        </div>
        <div class="footer">
          Thank you for shopping at Aura Luxe. For support, contact support@auraluxe.com
        </div>
        <script>
          window.onload = function() {
            window.print();
          }
        </script>
      </body>
      </html>
    ''';

    final win = web.window.open('', '_blank');
    win?.document.write(htmlContent.toJS);
    win?.document.close();
  }

  View _fulfillmentTimeline(Map<String, String> order) {
    final isPaid = order['payment_status'] == 'paid';
    final isShipped = order['fulfillment_status'] == 'delivered';

    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '12px',
        background: '#f8fafc',
        border: Border.all(color: '#e2e8f0'),
        display: Display.flex,
        flexDirection: FlexDirection.column,
        gap: '12px',
      ),
      children: [
        Text.strong('Fulfillment Timeline', dartStyle: const DartStyle(fontSize: '14px')),
        Timeline(
          items: [
            TimelineItem(
              title: 'Order Placed',
              description: 'Customer successfully submitted the checkout form.',
              tone: Tone.success,
            ),
            TimelineItem(
              title: isPaid ? 'Paid' : 'Unpaid',
              description: isPaid
                  ? 'Payment received and verified.'
                  : 'Awaiting customer payment confirmation.',
              tone: isPaid ? Tone.success : Tone.warning,
            ),
            TimelineItem(
              title: isShipped ? 'Shipped & Delivered' : (isPaid ? 'Ready to Ship' : 'Awaiting Payment'),
              description: isShipped
                  ? 'Fulfillment completed, item sent to carrier.'
                  : 'Fulfillment pending.',
              tone: isShipped ? Tone.success : (isPaid ? Tone.info : Tone.neutral),
            ),
          ],
        ),
        
        if (!isPaid || (!isShipped && isPaid))
          Row(
            dartStyle: const DartStyle(
              gap: '10px',
              margin: EdgeInsets.only(top: '8px'),
              alignItems: AlignItems.center,
            ),
            children: [
              if (!isPaid)
                Button(
                  child: 'Mark as Paid ✓',
                  onPressed: (_) => handleUpdateStatus(order['id'] ?? '', 'paymentStatus', 'paid'),
                  variant: ButtonVariant.solid,
                  tone: Tone.success,
                  dartStyle: const DartStyle(height: '36px', radius: '8px', fontSize: '13px'),
                ),
              if (isPaid && !isShipped)
                Button(
                  child: 'Ship Order 📦',
                  onPressed: (_) => handleUpdateStatus(order['id'] ?? '', 'fulfillmentStatus', 'delivered'),
                  variant: ButtonVariant.solid,
                  tone: Tone.info,
                  dartStyle: const DartStyle(height: '36px', radius: '8px', fontSize: '13px'),
                ),
            ],
          ),
      ],
    );
  }

  View _orderDetailModal() {
    final order = selectedOrder;
    if (order == null) return Container();

    final items = _parseItems(order['items']);
    final double subtotal = _calculateItemsSubtotal(items);
    final double discount = double.tryParse(order['discount']?.toString() ?? '0') ?? 0.0;
    final double totalVal = double.tryParse(order['total']?.toString() ?? '0') ?? 0.0;

    return Modal(
      open: order != null,
      title: 'Order Details — ${order['number']}',
      onClose: (_) => setState(() => selectedOrder = null),
      child: Container(
        dartStyle: const DartStyle(
          display: Display.grid,
          gap: '24px',
          width: '100%',
          maxWidth: '650px',
        ),
        children: [
          Row(
            dartStyle: const DartStyle(
              display: Display.grid,
              gridTemplateColumns: '1fr 1fr',
              gap: '18px',
            ),
            children: [
              Container(
                dartStyle: const DartStyle(
                  padding: EdgeInsets.all('16px'),
                  radius: '12px',
                  background: '#f8fafc',
                  border: Border.all(color: '#e2e8f0'),
                ),
                children: [
                  Text.strong('Customer Profile', dartStyle: const DartStyle(fontSize: '14px', display: Display.block, margin: EdgeInsets.only(bottom: '8px'))),
                  Text.p(order['customer_name'] ?? '—', dartStyle: const DartStyle(fontWeight: 700, fontSize: '13px', margin: EdgeInsets.only(bottom: '4px'))),
                  Text.p(order['customer_email'] ?? '', dartStyle: const DartStyle(color: '#64748b', fontSize: '12px', margin: EdgeInsets.all(0))),
                ],
              ),
              Container(
                dartStyle: const DartStyle(
                  padding: EdgeInsets.all('16px'),
                  radius: '12px',
                  background: '#f8fafc',
                  border: Border.all(color: '#e2e8f0'),
                ),
                children: [
                  Text.strong('Shipping Address', dartStyle: const DartStyle(fontSize: '14px', display: Display.block, margin: EdgeInsets.only(bottom: '8px'))),
                  Text.p(order['shipping_address'] ?? '—', dartStyle: const DartStyle(fontSize: '13px', lineHeight: 1.4, margin: EdgeInsets.all(0))),
                ],
              ),
            ],
          ),

          _fulfillmentTimeline(order),

          Container(
            dartStyle: const DartStyle(
              border: Border.all(color: '#e2e8f0'),
              radius: '12px',
              overflow: Overflow.hidden,
            ),
            children: [
              DataTable(
                columns: const [
                  TableColumn(key: 'name', label: 'Item Description'),
                  TableColumn(key: 'qty', label: 'Qty'),
                  TableColumn(key: 'price', label: 'Price'),
                  TableColumn(key: 'total', label: 'Total'),
                ],
                rows: [
                  for (final item in items)
                    TableRowData(
                      key: item['id']?.toString() ?? '',
                      cells: {
                        'name': Text.strong(item['name']?.toString() ?? '', dartStyle: const DartStyle(fontSize: '13px')),
                        'qty': item['quantity']?.toString() ?? '1',
                        'price': '\$${(double.tryParse(item['price']?.toString() ?? '0') ?? 0.0).toStringAsFixed(2)}',
                        'total': '\$${((double.tryParse(item['price']?.toString() ?? '0') ?? 0.0) * (int.tryParse(item['quantity']?.toString() ?? '1') ?? 1)).toStringAsFixed(2)}',
                      },
                    ),
                ],
              ),
            ],
          ),

          Row(
            dartStyle: const DartStyle(
              display: Display.flex,
              justifyContent: JustifyContent.end,
            ),
            children: [
              Container(
                dartStyle: const DartStyle(
                  width: '240px',
                ),
                children: [
                  _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
                  if (discount > 0)
                    _summaryRow('Discount', '-\$${discount.toStringAsFixed(2)}', color: '#ef4444'),
                  _summaryRow('Grand Total', '\$${totalVal.toStringAsFixed(2)}', isBold: true),
                ],
              ),
            ],
          ),

          Row(
            dartStyle: const DartStyle(
              display: Display.flex,
              justifyContent: JustifyContent.between,
              alignItems: AlignItems.center,
              margin: EdgeInsets.only(top: '12px'),
            ),
            children: [
              Button(
                child: 'Print Invoice 📄',
                onPressed: (_) => printInvoice(order),
                variant: ButtonVariant.solid,
                tone: Tone.neutral,
                dartStyle: const DartStyle(
                  height: '42px',
                  radius: '10px',
                  padding: EdgeInsets.symmetric(horizontal: '16px'),
                ),
              ),
              Link(
                href: '/api/orders/${order['id']}/invoice',
                target: '_blank',
                child: 'Download Invoice 📥',
                variant: ButtonVariant.solid,
                tone: Tone.info,
                dartStyle: const DartStyle(
                  height: '42px',
                  radius: '10px',
                  padding: EdgeInsets.symmetric(horizontal: '16px'),
                  display: Display.inlineFlex,
                  alignItems: AlignItems.center,
                  textDecoration: TextDecorationStyle.none,
                ),
              ),
              Button(
                child: 'Close Details',
                onPressed: (_) => setState(() => selectedOrder = null),
                variant: ButtonVariant.outline,
                dartStyle: const DartStyle(
                  height: '42px',
                  radius: '10px',
                  padding: EdgeInsets.symmetric(horizontal: '16px'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
