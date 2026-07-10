import 'package:flint_dart/model.dart';
import 'package:flint_dart/schema.dart';

class User extends Model<User> {
  User() : super(() => User());

  String get name => getAttribute("name") ?? "";
  String get email => getAttribute("email") ?? "";
  String get password => getAttribute("password") ?? "";
  String? get profilePicUrl => getAttribute("profilePicUrl");
  String get role => getAttribute("role") ?? "customer";
  String get shippingAddress => getAttribute("shipping_address") ?? "";
  String get wishlist => getAttribute("wishlist") ?? "[]";

  @override
  List<String> get conceal => ["password"];

  @override
  Table get table => Table(
        name: 'users',
        columns: [
          Column(name: 'name', type: ColumnType.string, length: 255),
          Column(name: 'email', type: ColumnType.string, length: 255),
          Column(
            name: 'password',
            type: ColumnType.string,
          ),
          Column(
            name: 'profilePicUrl',
            type: ColumnType.string,
            isNullable: true,
          ),
          Column(
            name: 'role',
            type: ColumnType.string,
            length: 40,
            isNullable: true,
          ),
          Column(
            name: 'shipping_address',
            type: ColumnType.text,
            isNullable: true,
          ),
          Column(
            name: 'wishlist',
            type: ColumnType.text,
            isNullable: true,
          ),
        ],
      );
}
