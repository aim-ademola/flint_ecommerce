import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/blog_model.dart';

class BlogController extends Controller {
  Future<Response> index() async {
    final list = await Blog().all();
    return res.json({
      'status': 'success',
      'data': list.map((b) => b.toMap()).toList(),
    });
  }

  Future<Response> store() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        'title': 'required|string|min:2|max:255',
        'content': 'required|string',
      });

      final title = body['title'].toString().trim();
      final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

      final blog = await Blog().create({
        'title': title,
        'slug': slug,
        'excerpt': body['excerpt']?.toString().trim() ?? '',
        'content': body['content'].toString().trim(),
        'author': body['author']?.toString().trim() ?? 'Admin',
        'image_url': body['imageUrl']?.toString().trim() ?? '',
        'published_at': body['publishedAt']?.toString().trim() ?? 'July 8, 2026',
      });

      return res.status(201).json({
        'status': 'success',
        'message': 'Blog post created.',
        'data': blog?.toMap(),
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
        return res.status(400).json({'status': 'error', 'message': 'Blog post ID required.'});
      }

      final blog = await Blog().find(id);
      if (blog == null) {
        return res.status(404).json({'status': 'error', 'message': 'Blog post not found.'});
      }

      final body = await req.json();
      final updates = <String, dynamic>{};

      if (body['title'] != null) {
        updates['title'] = body['title'].toString().trim();
        updates['slug'] = (updates['title'] as String).toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
      }
      if (body['excerpt'] != null) {
        updates['excerpt'] = body['excerpt'].toString().trim();
      }
      if (body['content'] != null) {
        updates['content'] = body['content'].toString().trim();
      }
      if (body['author'] != null) {
        updates['author'] = body['author'].toString().trim();
      }
      if (body['imageUrl'] != null) {
        updates['image_url'] = body['imageUrl'].toString().trim();
      }
      if (body['publishedAt'] != null) {
        updates['published_at'] = body['publishedAt'].toString().trim();
      }

      await blog.update(data: updates);
      final updated = await Blog().find(id);

      return res.json({
        'status': 'success',
        'message': 'Blog post updated.',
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
        return res.status(400).json({'status': 'error', 'message': 'Blog post ID required.'});
      }

      final blog = await Blog().find(id);
      if (blog == null) {
        return res.status(404).json({'status': 'error', 'message': 'Blog post not found.'});
      }

      await blog.delete();
      return res.json({'status': 'success', 'message': 'Blog post deleted.'});
    } catch (e) {
      return res.status(500).json({'status': 'error', 'message': e.toString()});
    }
  }
}
