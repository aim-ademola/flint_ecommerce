import 'dart:isolate';

import 'package:flint_dart/schema.dart';
import 'package:flint_commerce_starter/models/order_model.dart';
import 'package:flint_commerce_starter/models/product_model.dart';
import 'package:flint_commerce_starter/models/user_model.dart';
import 'package:flint_commerce_starter/models/category_model.dart';
import 'package:flint_commerce_starter/models/blog_model.dart';
import 'package:flint_commerce_starter/models/chat_message_model.dart';
import 'package:flint_commerce_starter/models/coupon_model.dart';

void main(_, SendPort? sendPort) {
  runTableRegistry([
    User().table,
    Product().table,
    Order().table,
    Category().table,
    Blog().table,
    ChatMessage().table,
    Coupon().table,
  ], _, sendPort);
}
