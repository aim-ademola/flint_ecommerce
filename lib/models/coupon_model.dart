import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class Coupon extends Model<Coupon> {
  Coupon() : super(() => Coupon());

  String get code => getAttribute('code') ?? '';
  String get type => getAttribute('type') ?? 'percentage'; // 'percentage' or 'fixed'
  double get value => (getAttribute('value') ?? 0.0).toDouble();
  int get active => getAttribute('active') ?? 1; // 1 = active, 0 = inactive

  @override
  Table get table => Table(
        name: 'coupons',
        columns: [
          Column(name: 'code', type: ColumnType.string, length: 50),
          Column(name: 'type', type: ColumnType.string, length: 20),
          Column(name: 'value', type: ColumnType.double),
          Column(name: 'active', type: ColumnType.integer, defaultValue: 1),
        ],
      );
}
