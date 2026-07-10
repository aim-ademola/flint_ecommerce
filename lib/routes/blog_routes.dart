import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/blog_controller.dart';

class BlogRoutes extends RouteGroup {
  @override
  String get prefix => '/api';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final blogs = app.controller(BlogController.new);

    blogs.get('/admin/blogs', (c) => c.index());
    blogs.post('/admin/blogs', (c) => c.store());
    blogs.put('/admin/blogs/:id', (c) => c.update());
    blogs.delete('/admin/blogs/:id', (c) => c.destroy());
  }
}
