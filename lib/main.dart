import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/routes/app_routes.dart';

void main() {
  final app = Flint(
    withDefaultMiddleware: true,
    autoConnectDb: false,
    enableSwaggerDocs: true,
  );

  // Mount all storefront, admin, and API routes.
  app.routes(AppRoutes());

  app.listen(hotReload: true);
}
