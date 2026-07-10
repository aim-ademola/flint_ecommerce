import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/controllers/auth_controller.dart';
import 'package:flint_commerce_starter/models/product_model.dart';
import 'package:flint_commerce_starter/models/blog_model.dart';
import 'package:flint_commerce_starter/models/user_model.dart';
import 'package:flint_commerce_starter/models/order_model.dart';
import 'auth_routes.dart';
import 'commerce_api_routes.dart';
import 'user_routes.dart';
import 'product_routes.dart';
import 'category_routes.dart';
import 'blog_routes.dart';
import 'order_routes.dart';
import 'chat_routes.dart';
import 'package:flint_commerce_starter/models/category_model.dart';

/// Main route group for the Flint Commerce Starter.
class AppRoutes extends RouteGroup {
  @override
  String get prefix => '';

  @override
  List<Middleware> get middlewares => [];

  @override
  void register(Flint app) {
    app.get('/', (Context ctx) async {
      return ctx.res?.page(
        'Landing',
        title: 'Aura Luxe | Curated Lifestyle Essentials',
        props: await CommerceApiRoutes.storefrontProps(ctx.req.query),
      );
    });

    app.get('/store', (Context ctx) async {
      return ctx.res?.page(
        'Storefront',
        title: 'Aura Luxe Storefront',
        props: await CommerceApiRoutes.storefrontProps(ctx.req.query),
      );
    });

    app.get('/store/products/:slug', (Context ctx) async {
      final slug = ctx.req.params['slug'];
      if (slug == null || slug.isEmpty) {
        return ctx.res?.redirect('/store');
      }

      final product = await Product().firstWhere('slug', slug);
      if (product == null) {
        return ctx.res?.redirect('/store');
      }

      final storefrontProps = await CommerceApiRoutes.storefrontProps();

      return ctx.res?.page(
        'ProductDetail',
        title: '${product.name} | Aura Luxe',
        props: {
          ...storefrontProps,
          'product': {
            'id': product.id,
            'name': product.name,
            'slug': product.slug,
            'sku': product.sku,
            'description': product.description ?? '',
            'price': product.price,
            'currency': product.currency,
            'inventory': product.inventory,
            'category': product.category,
            'rating': product.rating,
            'image_url': product.imageUrl,
          },
        },
      );
    });

    app.get('/blogs', (Context ctx) async {
      return ctx.res?.page(
        'BlogsList',
        title: 'Aura Luxe Journal',
        props: await CommerceApiRoutes.storefrontProps(),
      );
    });

    app.get('/blogs/:slug', (Context ctx) async {
      final slug = ctx.req.params['slug'];
      if (slug == null || slug.isEmpty) {
        return ctx.res?.redirect('/blogs');
      }

      final blog = await Blog().firstWhere('slug', slug);
      if (blog == null) {
        return ctx.res?.redirect('/blogs');
      }

      final storefrontProps = await CommerceApiRoutes.storefrontProps();

      return ctx.res?.page(
        'BlogDetail',
        title: '${blog.title} | Aura Luxe Journal',
        props: {
          ...storefrontProps,
          'blog': {
            'id': blog.id,
            'title': blog.title,
            'slug': blog.slug,
            'excerpt': blog.excerpt,
            'content': blog.content,
            'author': blog.author,
            'image_url': blog.imageUrl,
            'published_at': blog.publishedAt,
          },
        },
      );
    });

    app.get('/admin', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin');
      }
      return ctx.res?.page(
        'AdminDashboard',
        title: 'Flint Commerce Admin',
        props: await CommerceApiRoutes.adminProps(),
      );
    });

    app.get('/admin/products', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin/products');
      }
      final products = await Product().all();
      final categories = await Category().all();
      return ctx.res?.page(
        'AdminProducts',
        title: 'Products | Aura Luxe Admin',
        props: {
          'products': products.map((p) => p.toMap()).toList(),
          'categories': categories.map((c) => c.toMap()).toList(),
        },
      );
    });

    app.get('/admin/categories', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin/categories');
      }
      final categories = await Category().all();
      return ctx.res?.page(
        'AdminCategories',
        title: 'Categories | Aura Luxe Admin',
        props: {
          'categories': categories.map((c) => c.toMap()).toList(),
        },
      );
    });

    app.get('/admin/blogs', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin/blogs');
      }
      final blogs = await Blog().all();
      return ctx.res?.page(
        'AdminBlogs',
        title: 'Blogs | Aura Luxe Admin',
        props: {
          'blogs': blogs.map((b) => b.toMap()).toList(),
        },
      );
    });

    app.get('/admin/users', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin/users');
      }
      final users = await User().all();
      return ctx.res?.page(
        'AdminUsers',
        title: 'Users | Aura Luxe Admin',
        props: {
          'users': users.map((u) => u.toMap()).toList(),
        },
      );
    });

    app.get('/admin/orders', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin/orders');
      }
      final orders = await Order().all();
      return ctx.res?.page(
        'AdminOrders',
        title: 'Orders | Aura Luxe Admin',
        props: {
          'orders': orders.map((o) => o.toMap()).toList(),
        },
      );
    });

    app.get('/admin/chat', (Context ctx) async {
      if (!await AuthController.isOperatorToken(ctx.req.authToken)) {
        return ctx.res?.redirect('/login?next=/admin/chat');
      }
      return ctx.res?.page(
        'AdminChat',
        title: 'Inbox | Aura Luxe Admin',
        props: const {},
      );
    });

    app.get('/login', (Context ctx) async {
      return ctx.res?.page(
        'Login',
        title: 'Admin login | Aura Luxe',
        props: {
          'headline': 'Admin Dashboard',
          'subtitle':
              'Sign in as an operator to manage the store.\nDemo: admin@auraluxe.com / admin123',
          'endpoint': '/auth/login',
        },
      );
    });

    app.get('/register', (Context ctx) async {
      return ctx.res?.page(
        'Register',
        title: 'Create account',
        props: {
          'headline': 'Create an operator account',
          'subtitle': 'Start with a complete commerce admin workspace.',
          'endpoint': '/auth/register',
        },
      );
    });

    app.get('/customer/login', (Context ctx) async {
      return ctx.res?.page(
        'CustomerLogin',
        title: 'Customer login',
        props: {
          'headline': 'Welcome back',
          'subtitle': 'Sign in to shop the Flint Commerce catalog.',
        },
      );
    });

    app.get('/customer/register', (Context ctx) async {
      return ctx.res?.page(
        'CustomerRegister',
        title: 'Create customer account',
        props: {
          'headline': 'Create customer account',
          'subtitle': 'Shop with a clean glassmorphism experience.',
        },
      );
    });

    app.get('/customer/dashboard', (Context ctx) async {
      final token = ctx.req.authToken;
      // Client-side session; just serve the shell — auth enforced by API call
      return ctx.res?.page(
        'CustomerDashboard',
        title: 'My Account | Aura Luxe',
        props: {
          'token': token ?? '',
        },
      );
    });

    app.routes(AuthRoutes());
    app.routes(CommerceApiRoutes());
    app.routes(ProductRoutes());
    app.routes(CategoryRoutes());
    app.routes(BlogRoutes());
    app.routes(OrderRoutes());
    app.routes(ChatRoutes());
    app.routes(
      UserRoutes(),
      children: [],
    );
  }
}
