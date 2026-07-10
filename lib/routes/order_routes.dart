import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/order_controller.dart';

class OrderRoutes extends RouteGroup {
  @override
  String get prefix => '/api';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final orders = app.controller(OrderController.new);

    orders.get('/admin/orders', (c) => c.index());
    orders.put('/admin/orders/:id', (c) => c.update());
    orders.delete('/admin/orders/:id', (c) => c.destroy());
    orders.get('/orders/:id/invoice', (c) => c.downloadInvoice());
  }
}
