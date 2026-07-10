import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/user_model.dart';

class UserModelSeeder extends Seeder {
  @override
  Future<void> run() async {
    // ── Remove existing operator so re-seeding stays idempotent ────────────
    final existing = await User().firstWhere('email', 'admin@auraluxe.com');
    if (existing != null) await existing.delete();

    // ── Operator / Admin account ───────────────────────────────────────────
    await User().create({
      'name': 'Aura Admin',
      'email': 'admin@auraluxe.com',
      'password': 'admin123',
      'role': 'operator',
    });

    Log.debug('Seeded operator: admin@auraluxe.com / admin123');
  }
}
