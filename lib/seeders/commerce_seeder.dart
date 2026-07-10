import 'package:flint_dart/flint_dart.dart';
import 'package:flint_commerce_starter/models/product_model.dart';
import 'package:flint_commerce_starter/models/order_model.dart';
import 'package:flint_commerce_starter/models/category_model.dart';
import 'package:flint_commerce_starter/models/blog_model.dart';
import 'package:flint_commerce_starter/models/coupon_model.dart';
import 'package:flint_commerce_starter/models/user_model.dart';

class CommerceSeeder extends Seeder {
  @override
  Future<void> run() async {
    Log.debug('Truncating products, orders, categories, blogs, coupons tables...');
    await Product().truncate();
    await Order().truncate();
    await Category().truncate();
    await Blog().truncate();
    await Coupon().truncate();

    // Seed default coupon
    await Coupon().create({
      'code': 'FLINT20',
      'type': 'percentage',
      'value': 20.0,
      'active': 1,
    });

    // ── Customer accounts ──────────────────────────────────────────────────
    Log.debug('Seeding customer accounts...');

    // Remove any existing seeded customers so re-seeding is idempotent
    for (final email in ['maya@example.com', 'jon@example.com', 'aisha@example.com']) {
      final existing = await User().firstWhere('email', email);
      if (existing != null) await existing.delete();
    }

    await User().create({
      'name': 'Maya Okafor',
      'email': 'maya@example.com',
      'password': 'password',
      'role': 'customer',
      'shipping_address': '123 Pine St, San Francisco, CA 94111',
    });

    await User().create({
      'name': 'Jon Bell',
      'email': 'jon@example.com',
      'password': 'password',
      'role': 'customer',
      'shipping_address': '456 Oak Rd, Seattle, WA 98101',
    });

    await User().create({
      'name': 'Aisha Reed',
      'email': 'aisha@example.com',
      'password': 'password',
      'role': 'customer',
      'shipping_address': '789 Maple Ave, Brooklyn, NY 11201',
    });

    Log.debug('Seeding categories...');
    await Category().create({
      'name': 'Bags',
      'slug': 'bags',
      'image_url': '/assets/images/category_bags.png',
    });

    await Category().create({
      'name': 'Desk',
      'slug': 'desk',
      'image_url': '/assets/images/category_desk.png',
    });

    await Category().create({
      'name': 'Travel',
      'slug': 'travel',
      'image_url': '/assets/images/category_travel.png',
    });

    Log.debug('Seeding products...');
    await Product().create({
      'name': 'Arc Everyday Backpack',
      'slug': 'arc-everyday-backpack',
      'sku': 'FC-BAG-001',
      'description': 'A beautiful, ergonomic, and weatherproof everyday carry backpack designed for creative professionals.',
      'status': 'active',
      'price': 128.00,
      'currency': 'USD',
      'inventory': 42,
      'category': 'Bags',
      'rating': 4.8,
      'image_url': '/assets/images/arc_everyday_backpack.png',
    });

    await Product().create({
      'name': 'Focus Desk Lamp',
      'slug': 'focus-desk-lamp',
      'sku': 'FC-DSK-014',
      'description': 'Dimmable warm LED desk lamp with adjustable arm and solid oak base for optimal focus.',
      'status': 'active',
      'price': 84.00,
      'currency': 'USD',
      'inventory': 18,
      'category': 'Desk',
      'rating': 4.7,
      'image_url': '/assets/images/focus_desk_lamp.png',
    });

    await Product().create({
      'name': 'Modular Travel Kit',
      'slug': 'modular-travel-kit',
      'sku': 'FC-TRV-021',
      'description': 'Water-resistant tech and toiletry organizer with lay-flat design and modular elastic web loops.',
      'status': 'active',
      'price': 64.00,
      'currency': 'USD',
      'inventory': 9,
      'category': 'Travel',
      'rating': 4.6,
      'image_url': '/assets/images/modular_travel_kit.png',
    });

    Log.debug('Seeding initial orders...');
    await Order().create({
      'number': 'FC-1001',
      'customer_name': 'Maya Okafor',
      'customer_email': 'maya@example.com',
      'status': 'paid',
      'payment_status': 'paid',
      'fulfillment_status': 'packed',
      'currency': 'USD',
      'total': 212.00,
      'shipping_address': '123 Pine St, San Francisco, CA 94111',
      'items': [
        {
          'id': 'prod-arc-backpack',
          'name': 'Arc Everyday Backpack',
          'price': 128.00,
          'quantity': 1,
        },
        {
          'id': 'prod-focus-lamp',
          'name': 'Focus Desk Lamp',
          'price': 84.00,
          'quantity': 1,
        }
      ],
    });

    await Order().create({
      'number': 'FC-1002',
      'customer_name': 'Jon Bell',
      'customer_email': 'jon@example.com',
      'status': 'pending',
      'payment_status': 'unpaid',
      'fulfillment_status': 'unfulfilled',
      'currency': 'USD',
      'total': 128.00,
      'shipping_address': '456 Oak Rd, Seattle, WA 98101',
      'items': [
        {
          'id': 'prod-arc-backpack',
          'name': 'Arc Everyday Backpack',
          'price': 128.00,
          'quantity': 1,
        }
      ],
    });

    await Order().create({
      'number': 'FC-1003',
      'customer_name': 'Aisha Reed',
      'customer_email': 'aisha@example.com',
      'status': 'refunded',
      'payment_status': 'refunded',
      'fulfillment_status': 'returned',
      'currency': 'USD',
      'total': 64.00,
      'shipping_address': '789 Maple Ave, Brooklyn, NY 11201',
      'items': [
        {
          'id': 'prod-travel-kit',
          'name': 'Modular Travel Kit',
          'price': 64.00,
          'quantity': 1,
        }
      ],
    });

    Log.debug('Seeding blogs...');
    await Blog().create({
      'title': 'The Art of Mindful Travel',
      'slug': 'the-art-of-mindful-travel',
      'excerpt': 'Discover how modular packing and intentional carry items can completely transform your travel experience, helping you focus on the journey.',
      'content': 'Travel is more than visiting new places—it is about finding clarity. In a world full of clutter, mindful travel means carrying only what serves a purpose. By organizing your essentials in modular compartments, you free your mind from the stress of transit. We designed the Modular Travel Kit to bring order to your bag. When everything has a dedicated place, your pack feels lighter, and your mind remains open to new discoveries. Choose lightweight, high-utility items that serve multiple functions. Clean lines, resilient fabric, and simplicity are your best travel companions.',
      'author': 'Elena Rostova',
      'image_url': '/assets/images/blog_travel.png',
      'published_at': 'July 5, 2026',
    });

    await Blog().create({
      'title': 'Designing the Perfect Desk',
      'slug': 'designing-the-perfect-desk',
      'excerpt': 'A well-designed workspace is the secret to deep focus. Learn the key principles of lighting, materials, and organization to inspire daily productivity.',
      'content': 'Your desk is the canvas of your thoughts. A cluttered workspace leads to a cluttered mind. To foster creative focus, start by clearing away non-essential items and introducing organic elements. Warm lighting plays a critical role in calming the nervous system. The Focus Desk Lamp, with its warm LED light and solid oak base, creates a cozy yet professional atmosphere. Keep your daily stationery in clean organizer trays, and position your monitor to prevent strain. By choosing tactile natural materials like wood and wool, you design an environment that inspires thoughtful work.',
      'author': 'Marcus Vance',
      'image_url': '/assets/images/blog_desk.png',
      'published_at': 'June 28, 2026',
    });

    await Blog().create({
      'title': 'Why Sustainable Materials Matter',
      'slug': 'why-sustainable-materials-matter',
      'excerpt': 'Behind the scenes of our sourcing philosophy. Why we choose premium, ethically harvested oak wood and recycled Cordura nylon.',
      'content': 'Every object has a story, and that story begins at the source. At Aura Luxe, we believe that longevity is the truest form of sustainability. By crafting goods from rugged 1000D Cordura nylon and solid American oak wood, we build items that last a lifetime rather than end up in a landfill. Our oak is harvested from certified FSC-managed forests, and our textiles are manufactured with minimal water usage. When you invest in a premium, sustainable item, you support responsible manufacturing and choose a companion that ages beautifully alongside you.',
      'author': 'Sarah Jenkins',
      'image_url': '/assets/images/blog_materials.png',
      'published_at': 'May 14, 2026',
    });

    Log.debug('CommerceSeeder successfully populated database.');
  }
}
