import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';
import '../components/shared/chat_widget.dart';

class LandingPage extends StatefulComponent {
  LandingPage(this._props);

  final Map<String, dynamic> _props;
  Map<String, dynamic> get props => _props;

  String get brand => 'Aura Luxe';
  List<Map<String, String>> get categories => _mapList('categories');
  List<Map<String, String>> get products => _mapList('products');
  List<Map<String, String>> get blogs => _mapList('blogs');

  // --- Client-side State ---
  List<Map<String, dynamic>> cart = [];
  bool isCartOpen = false;

  @override
  void updateFrom(covariant LandingPage next) {
    // Keep props sync
  }

  int get cartCount => cart.fold(0, (sum, item) => sum + (item['quantity'] as int));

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

        // Hero Slider Section
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto', vertical: '32px'),
            padding: EdgeInsets.symmetric(horizontal: '24px'),
          ),
          children: [
            Slider(
              height: '460px',
              slides: [
                _sliderSlide(
                  title: 'The Bags Collection',
                  tagline: 'A clean, ergonomic carry experience designed for creative professionals.',
                  btnLabel: 'Shop Bags',
                  btnHref: '/store',
                  imgUrl: '/assets/images/category_bags.png',
                  bgColor: '#f1f5f9',
                ),
                _sliderSlide(
                  title: 'Elevate Your Workspace',
                  tagline: 'Create an environment of calm focus with warm LED lighting and oak accessories.',
                  btnLabel: 'Explore Desk Goods',
                  btnHref: '/store',
                  imgUrl: '/assets/images/category_desk.png',
                  bgColor: '#fef3c7',
                ),
                _sliderSlide(
                  title: 'Mindful Journeys',
                  tagline: 'Keep your gear organized in weatherproof, modular layouts designed to move.',
                  btnLabel: 'Shop Travel Kits',
                  btnHref: '/store',
                  imgUrl: '/assets/images/category_travel.png',
                  bgColor: '#e0f2fe',
                ),
              ],
            ),
          ],
        ),

        // Curated Category Preview Section
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto', vertical: '48px'),
            padding: EdgeInsets.symmetric(horizontal: '24px'),
          ),
          children: [
            Text.h2(
              'Curated Collections',
              dartStyle: const DartStyle(
                fontSize: '26px',
                fontWeight: 800,
                letterSpacing: '-0.02em',
                textAlign: TextAlign.center,
                margin: EdgeInsets.only(bottom: '32px'),
              ),
            ),
            Container(
              dartStyle: const DartStyle(
                display: Display.grid,
                gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
                gap: '24px',
              ),
              children: [
                for (final cat in categories) _categoryCard(cat),
              ],
            ),
          ],
        ),

        // Value Badges (Trust Elements)
        Container(
          dartStyle: const DartStyle(
            background: '#ffffff',
            padding: EdgeInsets.symmetric(vertical: '48px'),
          ),
          style: const {'border-top': '1px solid #e2e8f0', 'border-bottom': '1px solid #e2e8f0'},
          children: [
            Container(
              dartStyle: const DartStyle(
                maxWidth: '1200px',
                margin: EdgeInsets.symmetric(horizontal: 'auto'),
                padding: EdgeInsets.symmetric(horizontal: '24px'),
                display: Display.grid,
                gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))',
                gap: '32px',
              ),
              children: [
                _valueBadge(
                  icon: Icons.shield,
                  title: 'Premium Craftsmanship',
                  desc: 'Every item is backed by our 2-year quality and materials guarantee.',
                ),
                _valueBadge(
                  icon: Icons.globe,
                  title: 'Sustainable Sourcing',
                  desc: 'FSC-managed oak forests and certified recycled Cordura nylon threads.',
                ),
                _valueBadge(
                  icon: Icons.sparkles,
                  title: 'Carbon-Neutral Delivery',
                  desc: 'Eco-conscious shipping carriers for a cleaner carbon footprint.',
                ),
              ],
            ),
          ],
        ),

        // Latest Blog Articles Section
        if (blogs.isNotEmpty)
          Container(
            dartStyle: const DartStyle(
              maxWidth: '1200px',
              margin: EdgeInsets.symmetric(horizontal: 'auto', vertical: '64px'),
              padding: EdgeInsets.symmetric(horizontal: '24px'),
            ),
            children: [
              Row(
                dartStyle: const DartStyle(
                  display: Display.flex,
                  justifyContent: JustifyContent.between,
                  alignItems: AlignItems.end,
                  margin: EdgeInsets.only(bottom: '32px'),
                ),
                children: [
                  Column(
                    children: [
                      Text.h2(
                        'The Journal',
                        dartStyle: const DartStyle(
                          fontSize: '26px',
                          fontWeight: 800,
                          letterSpacing: '-0.02em',
                          margin: EdgeInsets.all(0),
                        ),
                      ),
                      Text.p(
                        'Thoughts on mindful packing, desk design, and sustainable living.',
                        dartStyle: const DartStyle(
                          fontSize: '14px',
                          color: '#64748b',
                          margin: EdgeInsets.only(top: '6px'),
                        ),
                      ),
                    ],
                  ),
                  Link(
                    href: '/blogs',
                    child: 'Read All Stories →',
                    dartStyle: const DartStyle(
                      fontSize: '14px',
                      color: '#4f46e5',
                      fontWeight: 700,
                    ),
                  ),
                ],
              ),
              Container(
                dartStyle: const DartStyle(
                  display: Display.grid,
                  gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))',
                  gap: '32px',
                ),
                children: [
                  for (final post in blogs.take(3)) _blogCard(post),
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

  View _sliderSlide({
    required String title,
    required String tagline,
    required String btnLabel,
    required String btnHref,
    required String imgUrl,
    required String bgColor,
  }) {
    return Container(
      dartStyle: DartStyle(
        width: '100%',
        height: '100%',
        background: bgColor,
        display: Display.flex,
        radius: '24px',
      ),
      children: [
        // Left Info Text
        Container(
          dartStyle: const DartStyle(
            width: '50%',
            padding: EdgeInsets.all('48px'),
            display: Display.flex,
            flexDirection: FlexDirection.column,
            justifyContent: JustifyContent.center,
            alignItems: AlignItems.start,
          ),
          children: [
            Text.h1(
              title,
              dartStyle: const DartStyle(
                fontSize: '38px',
                fontWeight: 800,
                letterSpacing: '-0.03em',
                lineHeight: 1.1,
                color: '#0f172a',
                margin: EdgeInsets.all(0),
              ),
            ),
            Text.p(
              tagline,
              dartStyle: const DartStyle(
                fontSize: '16px',
                lineHeight: 1.5,
                color: '#475569',
                margin: EdgeInsets.only(top: '16px', bottom: '32px'),
              ),
            ),
            Link(
              href: btnHref,
              child: btnLabel,
              variant: ButtonVariant.solid,
              dartStyle: const DartStyle(
                height: '46px',
                padding: EdgeInsets.symmetric(horizontal: '32px'),
                radius: '12px',
                background: '#0f172a',
                color: Colors.white,
                fontWeight: 700,
              ),
            ),
          ],
        ),
        // Right Image container
        Container(
          dartStyle: const DartStyle(
            width: '50%',
            height: '100%',
            overflow: Overflow.hidden,
            position: Position.relative,
          ),
          children: [
            FlintElement(
              'img',
              props: {
                'src': imgUrl,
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
      ],
    );
  }

  View _categoryCard(Map<String, String> cat) {
    final name = cat['name'] ?? '';
    final imageUrl = cat['image_url'] ?? '';

    return Container(
      dartStyle: const DartStyle(
        background: '#ffffff',
        radius: '20px',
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
        Container(
          dartStyle: const DartStyle(
            height: '220px',
            width: '100%',
            background: '#f1f5f9',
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
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('20px'),
            display: Display.flex,
            flexDirection: FlexDirection.column,
            alignItems: AlignItems.start,
          ),
          children: [
            Text.strong(name, dartStyle: const DartStyle(fontSize: '18px', fontWeight: 700)),
            Text.p(
              'Explore custom products crafted specifically for your daily $name needs.',
              dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', margin: EdgeInsets.only(top: '6px', bottom: '16px')),
            ),
            Link(
              href: '/store',
              child: 'Explore Collection →',
              dartStyle: const DartStyle(
                fontSize: '14px',
                color: '#4f46e5',
                fontWeight: 700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  View _valueBadge({required IconData icon, required String title, required String desc}) {
    return Column(
      dartStyle: const DartStyle(
        alignItems: AlignItems.center,
        textAlign: TextAlign.center,
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            width: '48px',
            height: '48px',
            radius: '24px',
            background: '#e0e7ff',
            display: Display.flex,
            alignItems: AlignItems.center,
            justifyContent: JustifyContent.center,
            color: '#4f46e5',
            margin: EdgeInsets.only(bottom: '16px'),
          ),
          children: [
            Icon(icon, size: 22),
          ],
        ),
        Text.strong(title, dartStyle: const DartStyle(fontSize: '16px', fontWeight: 700, color: '#0f172a')),
        Text.p(desc, dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', margin: EdgeInsets.only(top: '8px'), lineHeight: 1.5)),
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
              height: '180px',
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
            padding: EdgeInsets.all('20px'),
            display: Display.flex,
            flexDirection: FlexDirection.column,
            flex: 1,
          ),
          children: [
            Row(
              dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '8px')),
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
                  fontSize: '16px',
                  fontWeight: 700,
                  color: '#0f172a',
                  lineHeight: 1.3,
                  margin: EdgeInsets.only(bottom: '8px'),
                ),
              ),
            ),
            Text.p(
              excerpt,
              dartStyle: const DartStyle(fontSize: '13px', color: '#475569', lineHeight: 1.5, margin: EdgeInsets.only(bottom: '16px')),
            ),
            Container(dartStyle: const DartStyle(flex: 1)),
            Link(
              href: '/blogs/$slug',
              child: 'Read Article →',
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
