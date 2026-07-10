import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/category_model.dart';

class CategoryController extends Controller {
  Future<Response> index() async {
    final list = await Category().all();
    return res.json({
      'status': 'success',
      'data': list.map((c) => c.toMap()).toList(),
    });
  }

  Future<Response> store() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        'name': 'required|string|min:2|max:100',
      });

      final name = body['name'].toString().trim();
      final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

      final category = await Category().create({
        'name': name,
        'slug': slug,
        'image_url': body['imageUrl']?.toString().trim() ?? '',
      });

      return res.status(201).json({
        'status': 'success',
        'message': 'Category created.',
        'data': category?.toMap(),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({'status': 'error', 'errors': e.errors});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> update() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Category ID required.'});
      }

      final category = await Category().find(id);
      if (category == null) {
        return res.status(404).json({'status': 'error', 'message': 'Category not found.'});
      }

      final body = await req.json();
      final updates = <String, dynamic>{};

      if (body['name'] != null) {
        updates['name'] = body['name'].toString().trim();
        updates['slug'] = (updates['name'] as String).toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
      }
      if (body['imageUrl'] != null) {
        updates['image_url'] = body['imageUrl'].toString().trim();
      }

      await category.update(data: updates);
      final updated = await Category().find(id);

      return res.json({
        'status': 'success',
        'message': 'Category updated.',
        'data': updated?.toMap(),
      });
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }

  Future<Response> destroy() async {
    try {
      final id = req.params['id'];
      if (id == null || id.isEmpty) {
        return res.status(400).json({'status': 'error', 'message': 'Category ID required.'});
      }

      final category = await Category().find(id);
      if (category == null) {
        return res.status(404).json({'status': 'error', 'message': 'Category not found.'});
      }

      await category.delete();
      return res.json({'status': 'success', 'message': 'Category deleted.'});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }
}
