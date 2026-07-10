import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';
import 'package:flint_commerce_starter/ui/components/shared/chat_widget.dart';

class BlogsListPage extends StatefulComponent {
  BlogsListPage(this._props);

  final Map<String, dynamic> _props;
  Map<String, dynamic> get props => _props;

  String get brand => 'Aura Luxe';
  List<Map<String, String>> get blogs => _mapList('blogs');

  @override
  void updateFrom(covariant BlogsListPage next) {
    // Keep props sync
  }

  @override
  View build() {
    return Container(
      props: const {'role': 'main'},
      dartStyle: const DartStyle(
        minHeight: '100vh',
        background: '#f8fafc',
        color: '#0f172a',
      ),
      children: [
        _nav(),

        // Blog Header Section
        Container(
          dartStyle: const DartStyle(
            background: 'linear-gradient(180deg, #f1f5f9, #f8fafc)',
            padding: EdgeInsets.symmetric(vertical: '64px'),
            textAlign: TextAlign.center,
          ),
          children: [
            Container(
              dartStyle: const DartStyle(
                maxWidth: '800px',
                margin: EdgeInsets.symmetric(horizontal: 'auto'),
                padding: EdgeInsets.symmetric(horizontal: '24px'),
              ),
              children: [
                Text.h1(
                  'The Aura Luxe Journal',
                  dartStyle: const DartStyle(
                    fontSize: '44px',
                    fontWeight: 800,
                    letterSpacing: '-0.03em',
                    color: '#0f172a',
                    margin: EdgeInsets.all(0),
                  ),
                ),
                Text.p(
                  'Intentional thoughts on daily organization, modern productivity, travel styling, and the art of craftsmanship.',
                  dartStyle: const DartStyle(
                    fontSize: '16px',
                    color: '#475569',
                    lineHeight: 1.6,
                    margin: EdgeInsets.only(top: '16px'),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Grid of articles
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto', vertical: '48px'),
            padding: EdgeInsets.symmetric(horizontal: '24px'),
          ),
          children: [
            if (blogs.isEmpty)
              Container(
                dartStyle: const DartStyle(
                  padding: EdgeInsets.symmetric(vertical: '64px'),
                  textAlign: TextAlign.center,
                ),
                children: [
                  Icon(Icons.document, size: 48, color: '#94a3b8'),
                  Text.strong('No stories found', dartStyle: const DartStyle(fontSize: '16px', margin: EdgeInsets.only(top: '16px'))),
                  Text.p('Check back soon for new articles.', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px', margin: EdgeInsets.only(top: '6px'))),
                ],
              )
            else
              Container(
                dartStyle: const DartStyle(
                  display: Display.grid,
                  gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))',
                  gap: '32px',
                ),
                children: [
                  for (final post in blogs) _blogCard(post),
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
                  dartStyle: const DartStyle(height: '38px', color: '#4f46e5', fontWeight: 700),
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

  View _blogCard(Map<String, String> post) {
    final title = post['title'] ?? '';
    final slug = post['slug'] ?? '';
    final excerpt = post['excerpt'] ?? '';
    final author = post['author'] ?? '';
    final date = post['published_at'] ?? '';
    final imageUrl = post['image_url'] ?? '';

    return Container(
      dartStyle: const DartStyle(
        background: '#ffffff',
        radius: '16px',
        border: Border.all(color: '#e2e8f0'),
        overflow: Overflow.hidden,
        display: Display.flex,
        flexDirection: FlexDirection.column,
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
          href: '/blogs/$slug',
          child: Container(
            dartStyle: const DartStyle(
              height: '200px',
              width: '100%',
              background: '#f8fafc',
            ),
            children: [
              if (imageUrl.isNotEmpty)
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
        ),
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('24px'),
            display: Display.flex,
            flexDirection: FlexDirection.column,
            flex: 1,
          ),
          children: [
            Row(
              dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '12px')),
              children: [
                Text.span(date, dartStyle: const DartStyle(fontSize: '11px', color: '#64748b', fontWeight: 600)),
                Text.span('•', dartStyle: const DartStyle(color: '#cbd5e1')),
                Text.span('By $author', dartStyle: const DartStyle(fontSize: '11px', color: '#64748b', fontWeight: 600)),
              ],
            ),
            Link(
              href: '/blogs/$slug',
              child: Text.strong(
                title,
                dartStyle: const DartStyle(
                  fontSize: '18px',
                  fontWeight: 800,
                  color: '#0f172a',
                  lineHeight: 1.3,
                  margin: EdgeInsets.only(bottom: '10px'),
                ),
              ),
            ),
            Text.p(
              excerpt,
              dartStyle: const DartStyle(fontSize: '14px', color: '#475569', lineHeight: 1.6, margin: EdgeInsets.only(bottom: '20px')),
            ),
            Container(dartStyle: const DartStyle(flex: 1)),
            Link(
              href: '/blogs/$slug',
              child: 'Read Full Article →',
              dartStyle: const DartStyle(
                fontSize: '13px',
                color: '#4f46e5',
                fontWeight: 700,
              ),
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
