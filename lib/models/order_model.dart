import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class Order extends Model<Order> {
  Order() : super(() => Order());

  String get number => getAttribute('number') ?? '';
  String get customerName => getAttribute('customer_name') ?? '';
  String get customerEmail => getAttribute('customer_email') ?? '';
  String get status => getAttribute('status') ?? '';
  String get paymentStatus => getAttribute('payment_status') ?? '';
  String get fulfillmentStatus => getAttribute('fulfillment_status') ?? '';
  String get currency => getAttribute('currency') ?? 'USD';
  double get total => (getAttribute('total') ?? 0.0).toDouble();
  String get shippingAddress => getAttribute('shipping_address') ?? '';
  dynamic get items => getAttribute('items');
  double get discount => (getAttribute('discount') ?? 0.0).toDouble();

  @override
  Table get table => Table(
        name: 'orders',
        columns: [
          Column(name: 'number', type: ColumnType.string, length: 40),
          Column(name: 'customer_name', type: ColumnType.string, length: 160),
          Column(name: 'customer_email', type: ColumnType.string, length: 255),
          Column(name: 'status', type: ColumnType.string, length: 40),
          Column(name: 'payment_status', type: ColumnType.string, length: 40),
          Column(name: 'fulfillment_status', type: ColumnType.string, length: 40),
          Column(name: 'currency', type: ColumnType.string, length: 3),
          Column(name: 'total', type: ColumnType.double),
          Column(name: 'shipping_address', type: ColumnType.text, isNullable: true),
          Column(name: 'items', type: ColumnType.json, isNullable: true),
          Column(name: 'discount', type: ColumnType.double, isNullable: true),
        ],
      );
}
