import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class Product extends Model<Product> {
  Product() : super(() => Product());

  String get name => getAttribute('name') ?? '';
  String get slug => getAttribute('slug') ?? '';
  String get sku => getAttribute('sku') ?? '';
  String? get description => getAttribute('description');
  String get status => getAttribute('status') ?? 'draft';
  double get price => (getAttribute('price') ?? 0.0).toDouble();
  String get currency => getAttribute('currency') ?? 'USD';
  int get inventory => getAttribute('inventory') ?? 0;
  String get category => getAttribute('category') ?? '';
  double get rating => (getAttribute('rating') ?? 5.0).toDouble();
  String get imageUrl => getAttribute('image_url') ?? '';

  @override
  Table get table => Table(
        name: 'products',
        columns: [
          Column(name: 'name', type: ColumnType.string, length: 255),
          Column(name: 'slug', type: ColumnType.string, length: 255),
          Column(name: 'sku', type: ColumnType.string, length: 80),
          Column(name: 'description', type: ColumnType.text, isNullable: true),
          Column(name: 'status', type: ColumnType.string, length: 40),
          Column(name: 'price', type: ColumnType.double),
          Column(name: 'currency', type: ColumnType.string, length: 3),
          Column(name: 'inventory', type: ColumnType.integer),
          Column(name: 'category', type: ColumnType.string, length: 100, isNullable: true),
          Column(name: 'rating', type: ColumnType.double, isNullable: true),
          Column(name: 'image_url', type: ColumnType.string, length: 255, isNullable: true),
        ],
      );
}
