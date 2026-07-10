import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/category_controller.dart';

class CategoryRoutes extends RouteGroup {
  @override
  String get prefix => '/api';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final categories = app.controller(CategoryController.new);

    categories.get('/admin/categories', (c) => c.index());
    categories.post('/admin/categories', (c) => c.store());
    categories.put('/admin/categories/:id', (c) => c.update());
    categories.delete('/admin/categories/:id', (c) => c.destroy());
  }
}
