import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class Category extends Model<Category> {
  Category() : super(() => Category());

  String get name => getAttribute('name') ?? '';
  String get slug => getAttribute('slug') ?? '';
  String get imageUrl => getAttribute('image_url') ?? '';

  @override
  Table get table => Table(
        name: 'categories',
        columns: [
          Column(name: 'name', type: ColumnType.string, length: 100),
          Column(name: 'slug', type: ColumnType.string, length: 100),
          Column(name: 'image_url', type: ColumnType.string, length: 255, isNullable: true),
        ],
      );
}
