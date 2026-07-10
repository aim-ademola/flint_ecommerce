import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class Blog extends Model<Blog> {
  Blog() : super(() => Blog());

  String get title => getAttribute('title') ?? '';
  String get slug => getAttribute('slug') ?? '';
  String get excerpt => getAttribute('excerpt') ?? '';
  String get content => getAttribute('content') ?? '';
  String get author => getAttribute('author') ?? '';
  String? get imageUrl => getAttribute('image_url');
  String get publishedAt => getAttribute('published_at') ?? '';

  @override
  Table get table => Table(
        name: 'blogs',
        columns: [
          Column(name: 'title', type: ColumnType.string, length: 255),
          Column(name: 'slug', type: ColumnType.string, length: 255),
          Column(name: 'excerpt', type: ColumnType.string, length: 500),
          Column(name: 'content', type: ColumnType.text),
          Column(name: 'author', type: ColumnType.string, length: 100),
          Column(name: 'image_url', type: ColumnType.string, length: 255, isNullable: true),
          Column(name: 'published_at', type: ColumnType.string, length: 50),
        ],
      );
}
