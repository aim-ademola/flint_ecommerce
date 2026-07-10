import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/auth_controller.dart';

/// Auth API routes for Flint Commerce starter.
class AuthRoutes extends RouteGroup {
  @override
  String get prefix => '/auth';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    final auth = app.controller(AuthController.new);

    // Operator Authentication
    auth.post('/register', (c) => c.register());
    auth.post('/login', (c) => c.login());
    auth.get('/me', (c) => c.me());
    auth.post('/login-with-google', (c) => c.loginWithGoogle());

    // Customer Authentication & Management
    auth.post('/customer/register', (c) => c.customerRegister());
    auth.post('/customer/login', (c) => c.customerLogin());
    auth.post('/customer/update-address', (c) => c.updateCustomerAddress());
  }
}
