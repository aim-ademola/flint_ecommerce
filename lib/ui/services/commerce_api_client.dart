import 'package:flint_dart/flint_ui.dart';
import 'customer_session.dart';

class CommerceApiClient {
  const CommerceApiClient._();

  static Future<Map<String, dynamic>> adminDashboard() async {
    final response = await clientRouter.get<Map<String, dynamic>>(
      '/api/admin/dashboard',
    );
    final payload = _unwrap(response.data, response.error);
    return payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : payload;
  }

  static Future<Map<String, dynamic>> storefront() async {
    final response = await clientRouter.get<Map<String, dynamic>>(
      '/api/catalog/products',
    );
    final payload = _unwrap(response.data, response.error);
    return {'products': payload['data'] ?? payload};
  }

  static Future<Map<String, dynamic>> submitAuth(
    String endpoint,
    Map<String, Object?> data,
  ) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      endpoint,
      body: data,
    );
    final payload = _unwrap(response.data, response.error);
    final dataPayload = payload['data'];
    if (dataPayload is Map<String, dynamic>) return dataPayload;
    return payload;
  }

  static Future<Map<String, dynamic>> createOrder(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/orders',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> customerRegister(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/auth/customer/register',
      body: data,
    );
    final payload = _unwrap(response.data, response.error);
    // Server returns { status, message, data: { token, user } }
    final inner = payload['data'];
    if (inner is Map<String, dynamic>) return inner;
    return payload;
  }

  static Future<Map<String, dynamic>> customerLogin(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/auth/customer/login',
      body: data,
    );
    final payload = _unwrap(response.data, response.error);
    // Server returns { status, message, data: { token, user } }
    final inner = payload['data'];
    if (inner is Map<String, dynamic>) return inner;
    return payload;
  }

  static Future<Map<String, dynamic>> updateCustomerAddress(String address) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/auth/customer/update-address',
      body: {'shippingAddress': address},
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> customerDashboard() async {
    final token = customerSession.token;
    final response = await clientRouter.get<Map<String, dynamic>>(
      '/api/customer/dashboard',
      headers: token != null && token.isNotEmpty
          ? {'Authorization': 'Bearer $token'}
          : {},
    );
    final payload = _unwrap(response.data, response.error);
    return payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : payload;
  }

  // ── Admin Product CRUD API ──────────────────────────────────────────────

  static Future<Map<String, dynamic>> adminProducts() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/products');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> createProduct(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/admin/products',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> updateProduct(String id, Map<String, Object?> data) async {
    final response = await clientRouter.put<Map<String, dynamic>>(
      '/api/admin/products/$id',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> deleteProduct(String id) async {
    final response = await clientRouter.delete<Map<String, dynamic>>('/api/admin/products/$id');
    return _unwrap(response.data, response.error);
  }

  // ── Admin Category CRUD API ─────────────────────────────────────────────

  static Future<Map<String, dynamic>> adminCategories() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/categories');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> createCategory(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/admin/categories',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> updateCategory(String id, Map<String, Object?> data) async {
    final response = await clientRouter.put<Map<String, dynamic>>(
      '/api/admin/categories/$id',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> deleteCategory(String id) async {
    final response = await clientRouter.delete<Map<String, dynamic>>('/api/admin/categories/$id');
    return _unwrap(response.data, response.error);
  }

  // ── Admin Blog CRUD API ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> adminBlogs() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/blogs');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> createBlog(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/admin/blogs',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> updateBlog(String id, Map<String, Object?> data) async {
    final response = await clientRouter.put<Map<String, dynamic>>(
      '/api/admin/blogs/$id',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> deleteBlog(String id) async {
    final response = await clientRouter.delete<Map<String, dynamic>>('/api/admin/blogs/$id');
    return _unwrap(response.data, response.error);
  }

  // ── Admin Order CRUD API ────────────────────────────────────────────────

  static Future<Map<String, dynamic>> adminOrders() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/orders');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> updateOrder(String id, Map<String, Object?> data) async {
    final response = await clientRouter.put<Map<String, dynamic>>(
      '/api/admin/orders/$id',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> deleteOrder(String id) async {
    final response = await clientRouter.delete<Map<String, dynamic>>('/api/admin/orders/$id');
    return _unwrap(response.data, response.error);
  }

  // ── Admin User Management API ───────────────────────────────────────────

  static Future<Map<String, dynamic>> adminUsers() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/users');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> deleteUser(String id) async {
    final response = await clientRouter.delete<Map<String, dynamic>>('/users/$id');
    return _unwrap(response.data, response.error);
  }

  // ── Support Chat API ───────────────────────────────────────────────────

  static Future<Map<String, dynamic>> fetchChatConversations() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/chat/conversations');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> fetchChatHistory(String email) async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/chat/history?email=${Uri.encodeComponent(email)}');
    return _unwrap(response.data, response.error);
  }

  // ── Coupons CRUD & Validation API ──────────────────────────────────────

  static Future<Map<String, dynamic>> adminCoupons() async {
    final response = await clientRouter.get<Map<String, dynamic>>('/api/admin/coupons');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> createCoupon(Map<String, Object?> data) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/admin/coupons',
      body: data,
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> deleteCoupon(String id) async {
    final response = await clientRouter.delete<Map<String, dynamic>>('/api/admin/coupons/$id');
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> validateCoupon(String code) async {
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/catalog/coupons/validate',
      body: {'code': code},
    );
    return _unwrap(response.data, response.error);
  }

  static Future<Map<String, dynamic>> toggleWishlist(String productId) async {
    final token = customerSession.token;
    final response = await clientRouter.post<Map<String, dynamic>>(
      '/api/customer/wishlist/toggle',
      body: {'productId': productId},
      headers: token != null && token.isNotEmpty
          ? {'Authorization': 'Bearer $token'}
          : {},
    );
    return _unwrap(response.data, response.error);
  }


  static Map<String, dynamic> _unwrap(Object? payload, Object? error) {
    if (error != null) {
      throw _errorPayload(error);
    }
    if (payload is Map<String, dynamic>) {
      if (payload['status'] == 'error') throw payload;
      return payload;
    }
    return const {};
  }

  static Map<String, dynamic> _errorPayload(Object error) {
    if (error is Map<String, dynamic>) return error;
    try {
      final data = (error as dynamic).data;
      if (data is Map<String, dynamic>) return data;
      if (data is Map) {
        return data.map((key, value) => MapEntry(key.toString(), value));
      }
    } catch (_) {}
    return {'status': 'error', 'message': error.toString()};
  }
}
