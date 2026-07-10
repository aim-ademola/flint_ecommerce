import 'package:flint_dart/mail.dart';

class OrderStatusMail extends ViewMailable {
  final String customerEmail;
  final Map<String, dynamic> mailData;

  OrderStatusMail({
    required this.customerEmail,
    required this.mailData,
  });

  @override
  String get subject => 'Aura Luxe Order Details Update - #${mailData['orderNumber']}';

  @override
  List<String> get to => [customerEmail];

  @override
  String get view => 'order_status_update';

  @override
  Map<String, dynamic> get data => mailData;
}
