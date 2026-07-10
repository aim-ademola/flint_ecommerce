import 'dart:convert';
import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/data/commerce_seed_data.dart';
import 'package:flint_commerce_starter/models/product_model.dart';
import 'package:flint_commerce_starter/models/order_model.dart';
import 'package:flint_commerce_starter/models/category_model.dart';
import 'package:flint_commerce_starter/models/blog_model.dart';
import 'package:flint_commerce_starter/models/user_model.dart';
import 'package:flint_commerce_starter/models/coupon_model.dart';

class CommerceController extends Controller {
  Future<Response> health() async {
    return res.json({
      'status': 'ok',
      'service': 'flint-commerce-starter',
      'frameworks': ['Flint Dart', 'Flint UI', 'Flutter'],
    });
  }

  Future<Response> products() async {
    final query = req.query;
    final search = query['search']?.toString() ?? '';
    final category = query['category']?.toString() ?? '';
    final sort = query['sort']?.toString() ?? '';

    var productQuery = Product().where('status', 'active');

    if (category.isNotEmpty) {
      productQuery = productQuery.where('category', category);
    }
    if (search.isNotEmpty) {
      productQuery = productQuery.whereContains('name', search);
    }

    if (sort == 'price_asc') {
      productQuery = productQuery.orderBy('price', asc: true);
    } else if (sort == 'price_desc') {
      productQuery = productQuery.orderBy('price', desc: true);
    } else if (sort == 'rating_desc') {
      productQuery = productQuery.orderBy('rating', desc: true);
    } else if (sort == 'name_asc') {
      productQuery = productQuery.orderBy('name', asc: true);
    }

    final list = await productQuery.all();
    return res.json(
        {'status': 'success', 'data': list.map((p) => p.toMap()).toList()});
  }

  Future<Response> categories() async {
    final list = await Category().all();
    return res.json(
        {'status': 'success', 'data': list.map((c) => c.toMap()).toList()});
  }

  Future<Response> blogs() async {
    final list = await Blog().all();
    return res.json(
        {'status': 'success', 'data': list.map((b) => b.toMap()).toList()});
  }

  Future<Response> orders() async {
    final list = await Order().all();
    return res.json(
        {'status': 'success', 'data': list.map((o) => o.toMap()).toList()});
  }

  Future<Response> customerDashboard() async {
    try {
      final token = req.authToken;
      if (token == null || token.isEmpty) {
        return res
            .status(401)
            .json({'status': 'error', 'message': 'Authentication required.'});
      }
      final userId = token.replaceFirst('commerce-token-', '');
      final user = await User().find(userId);
      if (user == null || user.role != 'customer') {
        return res.status(401).json({
          'status': 'error',
          'message': 'Customer authentication required.'
        });
      }

      final allOrders = await Order().all();
      final myOrders =
          allOrders.where((o) => o.customerEmail == user.email).toList();

      List<dynamic> wishlistIds = [];
      try {
        wishlistIds = jsonDecode(user.wishlist);
      } catch (_) {}

      final allProducts = await Product().all();
      final myWishlist = allProducts.where((p) => wishlistIds.contains(p.id)).toList();

      return res.json({
        'status': 'success',
        'data': {
          'user': {
            'id': user.id,
            'name': user.name,
            'email': user.email,
            'shippingAddress': user.shippingAddress,
            'wishlist': wishlistIds,
          },
          'orders': myOrders.map((o) => o.toMap()).toList(),
          'wishlist': myWishlist.map((p) => p.toMap()).toList(),
        },
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> adminDashboard() async {
    return res.json({'status': 'success', 'data': await adminDashboardData()});
  }

  Future<Response> adminNavigation() async {
    return res.json({'status': 'success', 'data': adminNavigationItems});
  }

  Future<Response> createOrder() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        'customerName': 'required|string|min:2|max:120',
        'customerEmail': 'required|email',
        'items': 'required',
      });

      final orderNum = 'FC-${DateTime.now().millisecondsSinceEpoch}';
      final discountVal =
          double.tryParse(body['discount']?.toString() ?? '') ?? 0.0;
      final subtotal = _totalFromItems(body['items']);
      final grandTotal = subtotal - discountVal;

      final email = body['customerEmail'].toString().trim().toLowerCase();
      final name = body['customerName'].toString().trim();
      final shippingAddress = body['shippingAddress']?.toString().trim() ?? '';

      // Auto-create customer user if not exists
      final existingUser = await User().firstWhere('email', email);
      if (existingUser == null) {
        await User().create({
          'name': name,
          'email': email,
          'password': 'password123',
          'role': 'customer',
          'shipping_address': shippingAddress,
        });
        Log.info('[ORDER] Auto-created customer account for $email');
      }

      final order = await Order().create({
        'number': orderNum,
        'customer_name': name,
        'customer_email': email,
        'status': 'pending',
        'payment_status': 'unpaid',
        'fulfillment_status': 'unfulfilled',
        'currency': 'USD',
        'total': grandTotal,
        'shipping_address': shippingAddress,
        'items': body['items'],
        'discount': discountVal,
      });

      return res.status(201).json({
        'status': 'success',
        'message': 'Order created.',
        'data': order?.toMap(),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({'status': 'error', 'errors': e.errors});
    } catch (e) {
      return res.status(500).json({
        'status': 'error',
        'message': e.toString(),
      });
    }
  }

  num _totalFromItems(Object? rawItems) {
    if (rawItems is! List) return 0;
    return rawItems.fold<num>(0, (sum, item) {
      if (item is! Map) return sum;
      final price = num.tryParse(item['price']?.toString() ?? '') ?? 0;
      final quantity = int.tryParse(item['quantity']?.toString() ?? '') ?? 1;
      return sum + (price * quantity);
    });
  }

  static Future<Map<String, dynamic>> storefrontData(
      [Map<String, String>? queryParams]) async {
    final search = queryParams?['search']?.toString() ?? '';
    final category = queryParams?['category']?.toString() ?? '';
    final sort = queryParams?['sort']?.toString() ?? '';

    var productQuery = Product().where('status', 'active');

    if (category.isNotEmpty) {
      final cat = await Category().firstWhere('slug', category);
      if (cat != null) {
        productQuery = productQuery.where('category', cat.name);
      }
    }

    if (search.isNotEmpty) {
      productQuery = productQuery.whereContains('name', search);
    }

    if (sort == 'price_asc') {
      productQuery = productQuery.orderBy('price', asc: true);
    } else if (sort == 'price_desc') {
      productQuery = productQuery.orderBy('price', desc: true);
    } else if (sort == 'rating_desc') {
      productQuery = productQuery.orderBy('rating', desc: true);
    } else if (sort == 'name_asc') {
      productQuery = productQuery.orderBy('name', asc: true);
    }

    final list = await productQuery.all();
    final catList = await Category().all();
    final blogList = await Blog().all();
    return {
      'brand': 'Aura Luxe',
      'headline': 'Aura Luxe — Curated Lifestyle Essentials',
      'subtitle':
          'Experience the art of mindful living with our beautifully crafted, organic, and ethically sourced lifestyle goods.',
      'categories': catList.map((c) => c.toMap()).toList(),
      'products': list.map((p) => p.toMap()).toList(),
      'blogs': blogList.map((b) => b.toMap()).toList(),
      'features': [
        'Organic Materials',
        'Premium Craftsmanship',
        'Mindful Design',
      ],
      'activeCategory': category,
      'searchQuery': search,
      'sortBy': sort.isEmpty ? 'featured' : sort,
    };
  }

  static Future<Map<String, dynamic>> adminDashboardData() async {
    final ordersList = await Order().all();
    final productsList = await Product().all();
    final allUsers = await User().all();
    final customersList = allUsers.where((u) => u.role == 'customer').toList();

    double revenueSum = ordersList.fold(0.0, (sum, o) => sum + o.total);

    return {
      'operator': 'Aura Admin',
      'metrics': [
        {
          'label': 'Revenue',
          'value': '\$${revenueSum.toStringAsFixed(2)}',
          'delta': '+18.4%'
        },
        {'label': 'Orders', 'value': '${ordersList.length}', 'delta': '+9.8%'},
        {
          'label': 'Customers',
          'value': '${customersList.length}',
          'delta': '+2 today'
        },
        {
          'label': 'Low stock',
          'value': '${productsList.where((p) => p.inventory < 10).length}',
          'delta': '-3 today'
        },
      ],
      'orders': ordersList.map((o) => o.toMap()).toList(),
      'products': productsList.map((p) => p.toMap()).toList(),
      'customers': customersList
          .map((u) => {
                'id': u.id,
                'name': u.name,
                'email': u.email,
                'shippingAddress': u.shippingAddress,
                'role': u.role,
              })
          .toList(),
      'navigation': adminNavigationItems,
      'workflows': commerceWorkflows,
    };
  }

  Future<Response> adminCoupons() async {
    try {
      final list = await Coupon().all();
      return res.json({
        'status': 'success',
        'data': list.map((c) => c.toMap()).toList(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> createCoupon() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        'code': 'required|string|min:2|max:50',
        'type': 'required|string',
        'value': 'required|double',
      });

      final code = body['code'].toString().trim().toUpperCase();
      final type = body['type'].toString().trim();
      final value = double.tryParse(body['value'].toString()) ?? 0.0;

      final existing = await Coupon().firstWhere('code', code);
      if (existing != null) {
        return res.status(400).json({
          'status': 'error',
          'message': 'A coupon with code "$code" already exists.',
        });
      }

      final coupon = await Coupon().create({
        'code': code,
        'type': type,
        'value': value,
        'active': 1,
      });

      return res.status(201).json({
        'status': 'success',
        'message': 'Coupon created.',
        'data': coupon?.toMap(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> deleteCoupon() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Coupon ID required.'});
      }

      final coupon = await Coupon().find(id);
      if (coupon == null) {
        return res.status(404).json({'status': 'error', 'message': 'Coupon not found.'});
      }

      await coupon.delete();
      return res.json({'status': 'success', 'message': 'Coupon deleted.'});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> validateCoupon() async {
    try {
      final body = await req.json();
      final code = body['code']?.toString().trim().toUpperCase() ?? '';
      if (code.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Coupon code is required.'});
      }

      final coupon = await Coupon().firstWhere('code', code);
      if (coupon == null || coupon.active != 1) {
        return res.status(404).json({
          'status': 'error',
          'message': 'Invalid or expired coupon code.',
        });
      }

      return res.json({
        'status': 'success',
        'data': coupon.toMap(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> toggleWishlist() async {
    try {
      final token = req.authToken;
      if (token == null || token.isEmpty) {
        return res
            .status(401)
            .json({'status': 'error', 'message': 'Authentication required.'});
      }
      final userId = token.replaceFirst('commerce-token-', '');
      final user = await User().find(userId);
      if (user == null || user.role != 'customer') {
        return res.status(401).json({
          'status': 'error',
          'message': 'Customer authentication required.'
        });
      }

      final body = await req.json();
      final productId = body['productId']?.toString() ?? '';
      if (productId.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Product ID required.'});
      }

      List<dynamic> list = [];
      try {
        list = jsonDecode(user.wishlist);
      } catch (_) {}

      if (list.contains(productId)) {
        list.remove(productId);
      } else {
        list.add(productId);
      }

      await user.update(data: {'wishlist': jsonEncode(list)});

      return res.json({
        'status': 'success',
        'message': 'Wishlist updated.',
        'wishlist': list,
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }
}
