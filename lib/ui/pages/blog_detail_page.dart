import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';
import 'package:flint_commerce_starter/ui/components/shared/chat_widget.dart';

class BlogDetailPage extends StatefulComponent {
  BlogDetailPage(this._props);

  final Map<String, dynamic> _props;
  Map<String, dynamic> get props => _props;

  String get brand => 'Aura Luxe';
  Map<String, dynamic> get blog => props['blog'] is Map ? props['blog'] as Map<String, dynamic> : const {};
  List<Map<String, String>> get products => _mapList('products');

  @override
  void updateFrom(covariant BlogDetailPage next) {
    // Keep props sync
  }

  @override
  View build() {
    final title = blog['title']?.toString() ?? '';
    final excerpt = blog['excerpt']?.toString() ?? '';
    final content = blog['content']?.toString() ?? '';
    final author = blog['author']?.toString() ?? '';
    final date = blog['published_at']?.toString() ?? '';
    final imageUrl = blog['image_url']?.toString() ?? '';

    return Container(
      props: const {'role': 'main'},
      dartStyle: const DartStyle(
        minHeight: '100vh',
        background: '#f8fafc',
        color: '#0f172a',
      ),
      children: [
        _nav(),

        // Breadcrumbs
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto'),
            padding: EdgeInsets.only(top: '24px', right: '24px', left: '24px'),
          ),
          children: [
            Row(
              dartStyle: const DartStyle(gap: '8px', alignItems: AlignItems.center),
              children: [
                Link(href: '/', child: 'Store', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px')),
                Text.span('/', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px')),
                Link(href: '/blogs', child: 'Journal', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px')),
                Text.span('/', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px')),
                Text.span(title, dartStyle: const DartStyle(color: '#0f172a', fontSize: '13px', fontWeight: 600)),
              ],
            ),
          ],
        ),

        // Main content grid
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto'),
            padding: EdgeInsets.symmetric(horizontal: '24px', vertical: '32px'),
            display: Display.grid,
            gridTemplateColumns: '3fr 1fr',
            gap: '48px',
          ),
          children: [
            // Left Column: The Article Content
            Column(
              children: [
                Row(
                  dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '16px')),
                  children: [
                    Container(
                      dartStyle: const DartStyle(
                        padding: EdgeInsets.symmetric(horizontal: '10px', vertical: '4px'),
                        radius: '6px',
                        background: '#e0e7ff',
                        color: '#4f46e5',
                        fontSize: '11px',
                        fontWeight: 700,
                      ),
                      children: [
                        Text.span('LIFESTYLE'),
                      ],
                    ),
                    Text.span(date, dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', fontWeight: 600)),
                    Text.span('•', dartStyle: const DartStyle(color: '#cbd5e1')),
                    Text.span('By $author', dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', fontWeight: 600)),
                  ],
                ),

                Text.h1(
                  title,
                  dartStyle: const DartStyle(
                    fontSize: '38px',
                    fontWeight: 800,
                    letterSpacing: '-0.03em',
                    lineHeight: 1.2,
                    color: '#0f172a',
                    margin: EdgeInsets.only(bottom: '24px'),
                  ),
                ),

                // Featured Header Image
                if (imageUrl.isNotEmpty)
                  Container(
                    dartStyle: const DartStyle(
                      width: '100%',
                      height: '400px',
                      radius: '20px',
                      overflow: Overflow.hidden,
                      margin: EdgeInsets.only(bottom: '32px'),
                    ),
                    children: [
                      FlintElement(
                        'img',
                        props: {
                          'src': imageUrl,
                          'alt': title,
                          'style': {
                            'width': '100%',
                            'height': '100%',
                            'object-fit': 'cover',
                          }
                        },
                      ),
                    ],
                  ),

                // Article Content Body
                Text.p(
                  excerpt,
                  dartStyle: const DartStyle(
                    fontSize: '18px',
                    color: '#334155',
                    lineHeight: 1.6,
                    fontWeight: 600,
                    margin: EdgeInsets.only(bottom: '24px'),
                  ),
                ),

                Text.p(
                  content,
                  dartStyle: const DartStyle(
                    fontSize: '16px',
                    color: '#334155',
                    lineHeight: 1.8,
                    margin: EdgeInsets.only(bottom: '24px'),
                  ),
                ),

                Container(
                  style: const {'border-top': '1px solid #cbd5e1'},
                  dartStyle: const DartStyle(
                    padding: EdgeInsets.only(top: '24px'),
                    display: Display.flex,
                    justifyContent: JustifyContent.between,
                    alignItems: AlignItems.center,
                  ),
                  children: [
                    Row(
                      dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center),
                      children: [
                        Text.span('Share:', dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', fontWeight: 700)),
                        Link(href: '#', child: 'Twitter', dartStyle: const DartStyle(color: '#4f46e5', fontSize: '13px')),
                        Link(href: '#', child: 'Facebook', dartStyle: const DartStyle(color: '#4f46e5', fontSize: '13px')),
                      ],
                    ),
                    Link(
                      href: '/blogs',
                      child: '← Back to Journal',
                      dartStyle: const DartStyle(color: '#0f172a', fontWeight: 700, fontSize: '13px'),
                    ),
                  ],
                ),
              ],
            ),

            // Right Column: Sidebar Recommended Products
            Column(
              children: [
                Text.strong(
                  'Featured Goods',
                  dartStyle: const DartStyle(
                    fontSize: '16px',
                    fontWeight: 800,
                    letterSpacing: '-0.02em',
                    color: '#0f172a',
                    margin: EdgeInsets.only(bottom: '16px'),
                  ),
                ),
                for (final prod in products.take(2)) _sidebarProductCard(prod),
              ],
            ),
          ],
        ),

        _footer(),
        ChatWidget(_props),
      ],
    );
  }

  View _nav() {
    final customerLoggedIn = customerSession.isLoggedIn;
    final customerName = customerSession.user['name']?.toString() ?? '';

    return Container(
      style: const {'border-bottom': '1px solid #e2e8f0'},
      dartStyle: const DartStyle(
        background: '#ffffff',
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto'),
            padding: EdgeInsets.symmetric(horizontal: '24px', vertical: '16px'),
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
          ),
          children: [
            Link(
              href: '/',
              child: Row(
                dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center),
                children: [
                  Container(
                    dartStyle: const DartStyle(
                      width: '36px',
                      height: '36px',
                      radius: '10px',
                      background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                      display: Display.flex,
                      alignItems: AlignItems.center,
                      justifyContent: JustifyContent.center,
                      color: Colors.white,
                    ),
                    children: [
                      Icon(Icons.shoppingCart, size: 20),
                    ],
                  ),
                  Text.strong(
                    brand,
                    dartStyle: const DartStyle(fontSize: '18px', fontWeight: 800, letterSpacing: '-0.02em', color: '#0f172a'),
                  ),
                ],
              ),
            ),
            Row(
              dartStyle: const DartStyle(gap: '16px', alignItems: AlignItems.center),
              children: [
                Link(
                  href: '/store',
                  child: 'Shop Store',
                  variant: ButtonVariant.ghost,
                  dartStyle: const DartStyle(height: '38px', color: '#475569', fontWeight: 600),
                ),
                Link(
                  href: '/blogs',
                  child: 'Journal',
                  variant: ButtonVariant.ghost,
                  dartStyle: const DartStyle(height: '38px', color: '#475569', fontWeight: 600),
                ),
                Container(
                  dartStyle: const DartStyle(width: '1px', height: '20px', background: '#cbd5e1'),
                ),
                if (customerLoggedIn) ...[
                  Text.span(
                    'Hello, $customerName',
                    dartStyle: const DartStyle(fontSize: '14px', fontWeight: 600, color: '#475569'),
                  ),
                  Button(
                    child: 'Logout',
                    onPressed: (_) {
                      customerSession.clear();
                      navigation.assign('/');
                    },
                    variant: ButtonVariant.ghost,
                    dartStyle: const DartStyle(height: '38px', color: '#ef4444'),
                  ),
                ] else ...[
                  Link(
                    href: '/customer/login',
                    child: 'Sign In',
                    variant: ButtonVariant.ghost,
                    dartStyle: const DartStyle(height: '38px', color: '#4f46e5', fontWeight: 600),
                  ),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }

  View _sidebarProductCard(Map<String, String> prod) {
    final name = prod['name'] ?? '';
    final slug = prod['slug'] ?? '';
    final priceVal = double.tryParse(prod['price'] ?? '') ?? 0.0;
    final imageUrl = prod['image_url'] ?? '';

    return Container(
      dartStyle: const DartStyle(
        background: '#ffffff',
        radius: '16px',
        border: Border.all(color: '#e2e8f0'),
        overflow: Overflow.hidden,
        display: Display.flex,
        flexDirection: FlexDirection.column,
        margin: EdgeInsets.only(bottom: '20px'),
        shadow: '0 4px 6px -1px rgba(0, 0, 0, 0.02)',
      ),
      style: const {
        'transition': 'transform 0.2s ease, box-shadow 0.2s ease',
        'hover': {
          'transform': 'translateY(-4px)',
          'box-shadow': '0 12px 20px -3px rgba(0, 0, 0, 0.08)',
        }
      },
      children: [
        Link(
          href: '/store/products/$slug',
          child: Container(
            dartStyle: const DartStyle(
              height: '140px',
              width: '100%',
              background: '#f8fafc',
            ),
            children: [
              if (imageUrl.isNotEmpty)
                FlintElement(
                  'img',
                  props: {
                    'src': imageUrl,
                    'alt': name,
                    'style': {
                      'width': '100%',
                      'height': '100%',
                      'object-fit': 'cover',
                    }
                  },
                ),
            ],
          ),
        ),
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('16px'),
            display: Display.flex,
            flexDirection: FlexDirection.column,
          ),
          children: [
            Link(
              href: '/store/products/$slug',
              child: Text.strong(
                name,
                dartStyle: const DartStyle(
                  fontSize: '14px',
                  fontWeight: 700,
                  color: '#0f172a',
                  margin: EdgeInsets.only(bottom: '4px'),
                ),
              ),
            ),
            Text.span(
              '\$${priceVal.toStringAsFixed(2)}',
              dartStyle: const DartStyle(fontSize: '14px', fontWeight: 800, color: '#4f46e5'),
            ),
          ],
        ),
      ],
    );
  }

  View _footer() {
    return Container(
      dartStyle: const DartStyle(
        background: '#0f172a',
        color: '#94a3b8',
        padding: EdgeInsets.only(top: '48px', right: '24px', bottom: '32px', left: '24px'),
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto'),
            display: Display.grid,
            gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))',
            gap: '40px',
          ),
          children: [
            // Column 1: Brand Info
            Column(
              children: [
                Row(
                  dartStyle: const DartStyle(gap: '10px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '16px')),
                  children: [
                    Container(
                      dartStyle: const DartStyle(
                        width: '28px',
                        height: '28px',
                        radius: '8px',
                        background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                        display: Display.flex,
                        alignItems: AlignItems.center,
                        justifyContent: JustifyContent.center,
                        color: Colors.white,
                      ),
                      children: [
                        Icon(Icons.shoppingCart, size: 14),
                      ],
                    ),
                    Text.strong(brand, dartStyle: const DartStyle(fontSize: '18px', fontWeight: 800, color: Colors.white)),
                  ],
                ),
                Text.p(
                  'Curated lifestyle essentials for mindful living. Organic materials, ethical production, and timeless utility.',
                  dartStyle: const DartStyle(fontSize: '13px', lineHeight: 1.6, color: '#64748b', margin: EdgeInsets.all(0)),
                ),
              ],
            ),
            // Column 2: Navigation Links
            Column(
              children: [
                Text.strong('Shop Catalog', dartStyle: const DartStyle(color: Colors.white, fontSize: '14px', margin: EdgeInsets.only(bottom: '16px'))),
                Link(href: '/store', child: 'All Products', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px', margin: EdgeInsets.only(bottom: '8px'))),
                Link(href: '/blogs', child: 'Aura Luxe Journal', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px', margin: EdgeInsets.only(bottom: '8px'))),
                Link(href: '/customer/login', child: 'Customer Login', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px', margin: EdgeInsets.only(bottom: '8px'))),
                Link(href: '/customer/register', child: 'Create Account', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px')),
              ],
            ),
            // Column 3: Customer Care
            Column(
              children: [
                Text.strong('Customer Care', dartStyle: const DartStyle(color: Colors.white, fontSize: '14px', margin: EdgeInsets.only(bottom: '16px'))),
                Text.p('Support: support@auraluxe.com', dartStyle: const DartStyle(fontSize: '13px', color: '#cbd5e1', margin: EdgeInsets.only(bottom: '8px'))),
                Text.p('Hours: Mon - Fri, 9am - 5pm', dartStyle: const DartStyle(fontSize: '13px', color: '#cbd5e1', margin: EdgeInsets.only(bottom: '8px'))),
                Text.p('Free returns within 30 days.', dartStyle: const DartStyle(fontSize: '13px', color: '#cbd5e1', margin: EdgeInsets.all(0))),
              ],
            ),
          ],
        ),
        // Separator & Bottom Row
        Container(
          style: const {'border-top': '1px solid rgba(255,255,255,0.08)'},
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.only(top: '40px', right: 'auto', left: 'auto'),
            padding: EdgeInsets.only(top: '24px'),
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
          ),
          children: [
            Text.span('© 2026 Aura Luxe. All rights reserved.', dartStyle: const DartStyle(fontSize: '12px', color: '#475569')),
            // Private Link to Admin
            Link(
              href: '/admin',
              child: 'Staff Portal',
              dartStyle: const DartStyle(
                fontSize: '12px',
                color: '#475569',
                textDecoration: TextDecorationStyle.underline,
              ),
              style: const {
                'hover': {'color': '#6366f1'},
              },
            ),
          ],
        ),
      ],
    );
  }

  List<Map<String, String>> _mapList(String key) {
    final raw = props[key];
    if (raw is List) {
      return raw.whereType<Map>().map((item) {
        return {
          for (final entry in item.entries)
            entry.key.toString(): entry.value?.toString() ?? '',
        };
      }).toList();
    }
    return const [];
  }
}
