import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/commerce_controller.dart';

class CommerceApiRoutes extends RouteGroup {
  @override
  String get prefix => '/api';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final commerce = app.controller(CommerceController.new);

    commerce.get('/health', (c) => c.health());
    commerce.get('/catalog/products', (c) => c.products());
    commerce.get('/catalog/categories', (c) => c.categories());
    commerce.get('/blogs', (c) => c.blogs());
    commerce.get('/orders', (c) => c.orders());
    commerce.post('/orders', (c) => c.createOrder());
    commerce.get('/admin/dashboard', (c) => c.adminDashboard());
    commerce.get('/admin/navigation', (c) => c.adminNavigation());
    commerce.get('/customer/dashboard', (c) => c.customerDashboard());
    commerce.get('/admin/coupons', (c) => c.adminCoupons());
    commerce.post('/admin/coupons', (c) => c.createCoupon());
    commerce.delete('/admin/coupons/:id', (c) => c.deleteCoupon());
    commerce.post('/catalog/coupons/validate', (c) => c.validateCoupon());
    commerce.post('/customer/wishlist/toggle', (c) => c.toggleWishlist());

  }

  static Future<Map<String, dynamic>> storefrontProps([Map<String, String>? queryParams]) async {
    return await CommerceController.storefrontData(queryParams);
  }

  static Future<Map<String, dynamic>> adminProps() async {
    return await CommerceController.adminDashboardData();
  }
}
