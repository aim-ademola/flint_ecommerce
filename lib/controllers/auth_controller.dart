import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/user_model.dart';

class AuthController extends Controller {
  // Operator Registration
  Future<Response> register() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        "email": "required|email",
        "name": "required|string|min:2|max:80",
        "password": "required|string|min:6",
      });

      final email = body['email'].toString().toLowerCase().trim();
      final existing = await User().firstWhere('email', email);
      if (existing != null) {
        return res.status(409).json({
          "status": "error",
          "message": "An account already exists for this email.",
          "errors": {
            "email": ["An account already exists for this email."]
          },
        });
      }

      final user = await User().create({
        'name': body['name'].toString().trim(),
        'email': email,
        'password': body['password'].toString(),
        'role': 'operator',
      });

      if (user == null) {
        throw Exception("Failed to register operator.");
      }

      res.setCookie(
        'auth.token',
        'commerce-token-${user.id}',
        maxAge: 60 * 60 * 8,
      );
      return res.json({
        "status": "success",
        "message": "Operator account created.",
        "data": _authPayload(user),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({"status": "error", "errors": e.errors});
    } catch (e) {
      return res.status(500).json({"status": "error", "message": e.toString()});
    }
  }

  // Operator Login
  Future<Response> login() async {
    try {
      final body = await req.json();
      await Validator.validate(
        body,
        {"email": "required|email", "password": "required|string"},
      );

      final email = body['email'].toString().toLowerCase().trim();
      final user = await User().firstWhere('email', email);

      if (user == null || user.password != body['password'] || user.role != 'operator') {
        return res.status(401).json({
          "status": "error",
          "message": "Invalid email or password.",
          "errors": {
            "email": ["Use demo@flintdart.dev / password or register first."]
          },
        });
      }

      res.setCookie(
        'auth.token',
        'commerce-token-${user.id}',
        maxAge: 60 * 60 * 8,
      );
      return res.json({
        "status": "success",
        "message": "Operator signed in.",
        "data": _authPayload(user),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({"status": "error", "errors": e.errors});
    } catch (e) {
      return res.status(500).json({"status": "error", "message": e.toString()});
    }
  }

  // Operator Me
  Future<Response> me() async {
    final token = req.authToken;
    final user = await _userFromToken(token);
    if (user == null || user.role != 'operator') {
      return res.status(401).json({
        "status": "error",
        "message": "Operator authentication required.",
      });
    }

    return res.json({
      "status": "success",
      "data": _publicUser(user),
    });
  }

  // Customer Registration
  Future<Response> customerRegister() async {
    try {
      final body = await req.json();
      await Validator.validate(body, {
        "email": "required|email",
        "name": "required|string|min:2|max:80",
        "password": "required|string|min:6",
      });

      final email = body['email'].toString().toLowerCase().trim();
      final existing = await User().firstWhere('email', email);
      if (existing != null) {
        return res.status(409).json({
          "status": "error",
          "message": "An account already exists for this email.",
          "errors": {
            "email": ["An account already exists for this email."]
          },
        });
      }

      final user = await User().create({
        'name': body['name'].toString().trim(),
        'email': email,
        'password': body['password'].toString(),
        'role': 'customer',
        'shipping_address': body['shippingAddress']?.toString().trim() ?? '',
      });

      if (user == null) {
        throw Exception("Failed to register customer.");
      }

      return res.json({
        "status": "success",
        "message": "Customer account created.",
        "data": _authPayload(user),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({"status": "error", "errors": e.errors});
    } catch (e) {
      return res.status(500).json({"status": "error", "message": e.toString()});
    }
  }

  // Customer Login
  Future<Response> customerLogin() async {
    try {
      final body = await req.json();
      await Validator.validate(
        body,
        {"email": "required|email", "password": "required|string"},
      );

      final email = body['email'].toString().toLowerCase().trim();
      final user = await User().firstWhere('email', email);

      if (user == null || user.password != body['password'] || user.role != 'customer') {
        return res.status(401).json({
          "status": "error",
          "message": "Invalid email or password.",
          "errors": {
            "email": ["Please register a customer account first."]
          },
        });
      }

      return res.json({
        "status": "success",
        "message": "Customer signed in.",
        "data": _authPayload(user),
      });
    } on ValidationException catch (e) {
      return res.status(422).json({"status": "error", "errors": e.errors});
    } catch (e) {
      return res.status(500).json({"status": "error", "message": e.toString()});
    }
  }

  // Update Customer Shipping Address
  Future<Response> updateCustomerAddress() async {
    try {
      final token = req.authToken;
      final user = await _userFromToken(token);
      if (user == null) {
        return res.status(401).json({
          "status": "error",
          "message": "Authentication required.",
        });
      }

      final body = await req.json();
      final address = body['shippingAddress']?.toString().trim() ?? '';
      
      await user.update(data: {'shipping_address': address});

      return res.json({
        "status": "success",
        "message": "Shipping address updated.",
        "data": {
          "shippingAddress": address,
        }
      });
    } catch (e) {
      return res.status(500).json({"status": "error", "message": e.toString()});
    }
  }

  Map<String, dynamic> _authPayload(User user) {
    return {
      "token": "commerce-token-${user.id}",
      "user": _publicUser(user),
    };
  }

  Map<String, dynamic> _publicUser(User user) {
    return {
      "id": user.id,
      "name": user.name,
      "email": user.email,
      "role": user.role,
      "shippingAddress": user.shippingAddress,
    };
  }

  static Future<bool> isOperatorToken(String? token) async {
    final user = await _userFromToken(token);
    return user != null && user.role == 'operator';
  }

  static Future<User?> _userFromToken(String? token) async {
    if (token == null || token.isEmpty) return null;
    final userId = token.replaceFirst('commerce-token-', '');
    try {
      return await User().find(userId);
    } catch (_) {
      return null;
    }
  }

  // Google Login mock
  Future<Response> loginWithGoogle() async {
    try {
      var user = await User().firstWhere('email', 'demo@flintdart.dev');
      if (user == null) {
        user = await User().create({
          'name': 'Flint Operator',
          'email': 'demo@flintdart.dev',
          'password': 'password',
          'role': 'operator',
        });
      }
      if (user == null) throw Exception("Failed to seed demo user");
      
      res.setCookie(
        'auth.token',
        'commerce-token-${user.id}',
        maxAge: 60 * 60 * 8,
      );
      return res.json({
        "status": "success",
        "message": "Google login placeholder completed.",
        "data": _authPayload(user),
      });
    } catch (e) {
      return res.status(401).json({"status": "error", "message": e.toString()});
    }
  }
}
