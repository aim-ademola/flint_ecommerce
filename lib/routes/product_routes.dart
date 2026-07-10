import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/product_controller.dart';

/// Product API routes for managing catalog items.
class ProductRoutes extends RouteGroup {
  @override
  String get prefix => '/api';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final products = app.controller(ProductController.new);

    // Product CRUD endpoints
    products.get('/admin/products', (c) => c.index());
    products.post('/admin/products', (c) => c.store());
    products.put('/admin/products/:id', (c) => c.update());
    products.delete('/admin/products/:id', (c) => c.destroy());
  }
}
