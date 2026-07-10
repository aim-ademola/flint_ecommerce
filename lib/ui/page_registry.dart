import 'package:flint_dart/flint_ui.dart';

import 'pages/admin_dashboard_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/storefront_page.dart';
import 'pages/customer_login_page.dart';
import 'pages/customer_register_page.dart';
import 'pages/customer_dashboard_page.dart';
import 'pages/product_detail_page.dart';
import 'pages/landing_page.dart';
import 'pages/blogs_list_page.dart';
import 'pages/blog_detail_page.dart';
import 'pages/admin_products_page.dart';
import 'pages/admin_categories_page.dart';
import 'pages/admin_blogs_page.dart';
import 'pages/admin_users_page.dart';
import 'pages/admin_orders_page.dart';
import 'pages/admin_chat_page.dart';
import 'pages/admin_coupons_page.dart';

final componentRegistry = PageRegistry({
  'Storefront': (props) => StorefrontPage(props),
  'AdminDashboard': (props) => AdminDashboardPage(props),
  'Login': (props) => LoginPage(props),
  'Register': (props) => RegisterPage(props),
  'CustomerLogin': (props) => CustomerLoginPage(props),
  'CustomerRegister': (props) => CustomerRegisterPage(props),
  'CustomerDashboard': (props) => CustomerDashboardPage(props),
  'ProductDetail': (props) => ProductDetailPage(props),
  'Landing': (props) => LandingPage(props),
  'BlogsList': (props) => BlogsListPage(props),
  'BlogDetail': (props) => BlogDetailPage(props),
  'AdminProducts': (props) => AdminProductsPage(props),
  'AdminCategories': (props) => AdminCategoriesPage(props),
  'AdminBlogs': (props) => AdminBlogsPage(props),
  'AdminUsers': (props) => AdminUsersPage(props),
  'AdminOrders': (props) => AdminOrdersPage(props),
  'AdminChat': (props) => AdminChatPage(props),
  'AdminCoupons': (props) => AdminCouponsPage(props),
});
