import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/product_model.dart';

/// Handles all product CRUD operations for the admin panel.
class ProductController extends Controller {
  // ── List ────────────────────────────────────────────────────────────────

  Future<Response> index() async {
    final list = await Product().all();
    return res.json({
      'status': 'success',
      'data': list.map((p) => p.toMap()).toList(),
    });
  }

  // ── Create ──────────────────────────────────────────────────────────────

  Future<Response> store() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        'name': 'required|string|min:2|max:255',
        'sku': 'required|string|min:2|max:80',
        'price': 'required',
      });

      final name = body['name'].toString().trim();
      final slug = _toSlug(name);

      final product = await Product().create({
        'name': name,
        'slug': slug,
        'sku': body['sku'].toString().trim(),
        'description': body['description']?.toString().trim() ?? '',
        'status': body['status']?.toString() ?? 'draft',
        'price': double.tryParse(body['price'].toString()) ?? 0.0,
        'currency': 'USD',
        'inventory': int.tryParse(body['inventory']?.toString() ?? '0') ?? 0,
        'category': body['category']?.toString().trim() ?? '',
        'rating': double.tryParse(body['rating']?.toString() ?? '5.0') ?? 5.0,
        'image_url': body['imageUrl']?.toString().trim() ?? '',
      });

      return res.status(201).json({
        'status': 'success',
        'message': 'Product created.',
        'data': product?.toMap(),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({'status': 'error', 'errors': e.errors});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  // ── Update ──────────────────────────────────────────────────────────────

  Future<Response> update() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res
            .status(400)
            .json({'status': 'error', 'message': 'Product ID is required.'});
      }

      final product = await Product().find(id);
      if (product == null) {
        return res
            .status(404)
            .json({'status': 'error', 'message': 'Product not found.'});
      }

      final body = await req.json();
      final updates = <String, dynamic>{};

      if (body['name'] != null) {
        updates['name'] = body['name'].toString().trim();
        updates['slug'] = _toSlug(updates['name'] as String);
      }
      if (body['sku'] != null) updates['sku'] = body['sku'].toString().trim();
      if (body['description'] != null)
        updates['description'] = body['description'].toString().trim();
      if (body['status'] != null) updates['status'] = body['status'].toString();
      if (body['price'] != null)
        updates['price'] =
            double.tryParse(body['price'].toString()) ?? product.price;
      if (body['inventory'] != null)
        updates['inventory'] =
            int.tryParse(body['inventory'].toString()) ?? product.inventory;
      if (body['category'] != null)
        updates['category'] = body['category'].toString().trim();
      if (body['imageUrl'] != null)
        updates['image_url'] = body['imageUrl'].toString().trim();

      await product.update(data: updates);
      final updated = await Product().find(id);

      return res.json({
        'status': 'success',
        'message': 'Product updated.',
        'data': updated?.toMap(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  // ── Delete ──────────────────────────────────────────────────────────────

  Future<Response> destroy() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res
            .status(400)
            .json({'status': 'error', 'message': 'Product ID is required.'});
      }

      final product = await Product().find(id);
      if (product == null) {
        return res
            .status(404)
            .json({'status': 'error', 'message': 'Product not found.'});
      }

      await product.delete();
      return res.json({'status': 'success', 'message': 'Product deleted.'});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  // ── Helper ───────────────────────────────────────────────────────────────

  String _toSlug(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
}
