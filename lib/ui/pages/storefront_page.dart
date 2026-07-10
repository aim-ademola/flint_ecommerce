import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';
import '../components/shared/chat_widget.dart';

class StorefrontPage extends StatefulComponent {
  StorefrontPage(Map<String, dynamic> props) : _props = props;

  Map<String, dynamic> _props;
  Map<String, dynamic> get props => _props;

  String get brand => 'Aura Luxe';
  String get headline => 'Aura Luxe — Curated Lifestyle Essentials';
  String get subtitle => 'Experience the art of mindful living with our beautifully crafted, organic, and ethically sourced lifestyle goods.';
  List<Map<String, String>> get products => _mapList('products');
  List<Map<String, String>> get categories => _mapList('categories');
  List<String> get features {
    return const ['Organic Materials', 'Premium Craftsmanship', 'Mindful Design'];
  }

  // --- Client-side State ---
  String activeCategory = '';
  String searchQuery = '';
  String sortBy = 'featured';
  List<Map<String, dynamic>> cart = [];
  bool isCartOpen = false;
  bool isCheckoutOpen = false;

  // Coupon State
  String couponInput = '';
  String appliedCouponCode = '';
  String appliedCouponType = 'percentage';
  double appliedCouponValue = 0.0;
  String couponError = '';
  String couponSuccess = '';

  // Checkout Form State
  final FormController checkoutForm = useForm({
    'name': '',
    'email': '',
    'address': '',
  });
  bool isSubmittingCheckout = false;
  String checkoutSuccessMessage = '';

  @override
  void updateFrom(covariant StorefrontPage next) {
    _props = next._props;
  }

  @override
  void didMount() {
    if (customerSession.isLoggedIn) {
      final user = customerSession.user;
      setState(() {
        checkoutForm.setField('name', user['name']?.toString() ?? '');
        checkoutForm.setField('email', user['email']?.toString() ?? '');
        checkoutForm.setField('address', user['shippingAddress']?.toString() ?? '');
      });
    }
  }

  Future<void> toggleWishlist(String productId) async {
    if (!customerSession.isLoggedIn) {
      navigation.assign('/customer/login');
      return;
    }

    try {
      final res = await CommerceApiClient.toggleWishlist(productId);
      if (res['status'] == 'success') {
        final user = Map<String, dynamic>.from(customerSession.user);
        user['wishlist'] = res['wishlist'];
        customerSession.updateUser(user);
        setState(() {});
      }
    } catch (_) {}
  }

  // --- Cart Actions ---
  void addToCart(Map<String, dynamic> product) {
    setState(() {
      final existingIndex = cart.indexWhere((item) => item['product']['id'] == product['id']);
      if (existingIndex >= 0) {
        cart[existingIndex]['quantity'] = (cart[existingIndex]['quantity'] as int) + 1;
      } else {
        cart.add({
          'product': product,
          'quantity': 1,
        });
      }
      isCartOpen = true; // Slide open the cart drawer so the user sees the change
    });
  }

  void incrementQuantity(int index) {
    setState(() {
      cart[index]['quantity'] = (cart[index]['quantity'] as int) + 1;
    });
  }

  void decrementQuantity(int index) {
    setState(() {
      final newQty = (cart[index]['quantity'] as int) - 1;
      if (newQty <= 0) {
        cart.removeAt(index);
      } else {
        cart[index]['quantity'] = newQty;
      }
    });
  }

  void removeFromCart(int index) {
    setState(() {
      cart.removeAt(index);
    });
  }

  // --- Coupon Logic ---
  Future<void> applyCoupon() async {
    final code = couponInput.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() {
        couponError = '';
        couponSuccess = '';
        appliedCouponCode = '';
        appliedCouponType = 'percentage';
        appliedCouponValue = 0.0;
      });
      return;
    }

    setState(() {
      couponError = '';
      couponSuccess = 'Validating...';
    });

    try {
      final res = await CommerceApiClient.validateCoupon(code);
      final coupon = res['data'];
      if (coupon is Map) {
        final type = coupon['type']?.toString() ?? 'percentage';
        final val = double.tryParse(coupon['value']?.toString() ?? '0') ?? 0.0;
        setState(() {
          appliedCouponCode = code;
          appliedCouponType = type;
          appliedCouponValue = val;
          couponError = '';
          couponSuccess = type == 'fixed' 
              ? 'Coupon applied: \$${val.toStringAsFixed(2)} discount!' 
              : 'Coupon applied: ${val.toStringAsFixed(0)}% discount!';
        });
      } else {
        setState(() {
          couponError = 'Invalid coupon response.';
          couponSuccess = '';
        });
      }
    } catch (e) {
      setState(() {
        couponError = 'Invalid or expired coupon code.';
        couponSuccess = '';
      });
    }
  }

  // --- Checkout Logic ---
  Future<void> handleCheckout(Object event) async {
    FlintEvent.preventDefault(event);
    if (cart.isEmpty) return;

    setState(() {
      isSubmittingCheckout = true;
      couponError = '';
    });

    try {
      final orderItems = cart.map((item) {
        final p = item['product'] as Map<String, dynamic>;
        return {
          'id': p['id'],
          'name': p['name'],
          'price': p['price'],
          'quantity': item['quantity'],
        };
      }).toList();

      final addressValue = checkoutForm.string('address');

      final orderData = {
        'customerName': checkoutForm.string('name'),
        'customerEmail': checkoutForm.string('email'),
        'shippingAddress': addressValue,
        'items': orderItems,
        'discount': discountAmount,
      };

      final payload = await CommerceApiClient.createOrder(orderData);
      final order = payload['data'];
      final orderNumber = order is Map ? order['number']?.toString() ?? 'FC-ORDER' : 'FC-ORDER';

      // Optionally update customer's address in DB
      if (customerSession.isLoggedIn && addressValue.isNotEmpty) {
        try {
          await CommerceApiClient.updateCustomerAddress(addressValue);
          final user = Map<String, dynamic>.from(customerSession.user);
          user['shippingAddress'] = addressValue;
          customerSession.updateUser(user);
        } catch (_) {}
      }

      setState(() {
        cart.clear();
        couponInput = '';
        appliedCouponCode = '';
        appliedCouponType = 'percentage';
        appliedCouponValue = 0.0;
        couponSuccess = '';
        isCheckoutOpen = false;
        checkoutSuccessMessage = orderNumber;
        isSubmittingCheckout = false;
      });
    } catch (e) {
      setState(() {
        isSubmittingCheckout = false;
        couponError = 'Checkout failed: ${e.toString()}';
      });
    }
  }

  // --- Calculations ---
  double get subtotal {
    double sum = 0.0;
    for (final item in cart) {
      final p = item['product'] as Map<String, dynamic>;
      final qty = item['quantity'] as int;
      final priceVal = double.tryParse(p['price']?.toString() ?? '') ?? 0.0;
      sum += priceVal * qty;
    }
    return sum;
  }

  double get discountAmount => appliedCouponType == 'fixed'
      ? appliedCouponValue
      : subtotal * (appliedCouponValue / 100.0);
  double get grandTotal => subtotal - discountAmount;
  int get cartCount => cart.fold(0, (sum, item) => sum + (item['quantity'] as int));

  // --- View Rendering ---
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
        _hero(),
        _catalog(),
        _cartDrawer(),
        _checkoutModal(),
        _successModal(),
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
                  dartStyle: const DartStyle(height: '38px', color: '#4f46e5', fontWeight: 700),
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
                  Link(
                    href: '/customer/dashboard',
                    child: 'My Account',
                    dartStyle: const DartStyle(
                      height: '38px',
                      color: '#4f46e5',
                      fontWeight: 600,
                      fontSize: '14px',
                    ),
                  ),
                  Button(
                    child: 'Logout',
                    onPressed: (_) {
                      customerSession.clear();
                      navigation.assign('/store');
                    },
                    variant: ButtonVariant.ghost,
                    dartStyle: const DartStyle(height: '38px', color: '#ef4444'),
                  ),
                ] else ...[
                  Link(
                    href: '/customer/login',
                    child: 'Customer Sign In',
                    variant: ButtonVariant.ghost,
                    dartStyle: const DartStyle(height: '38px', color: '#4f46e5', fontWeight: 600),
                  ),
                  Link(
                    href: '/customer/register',
                    child: 'Sign Up',
                    variant: ButtonVariant.solid,
                    dartStyle: const DartStyle(
                      height: '38px',
                      background: '#4f46e5',
                      color: Colors.white,
                      radius: '10px',
                    ),
                  ),
                ],
                Container(
                  dartStyle: const DartStyle(width: '1px', height: '20px', background: '#cbd5e1'),
                ),
                // Floating Cart Button
                Button(
                  onPressed: (_) {
                    setState(() {
                      isCartOpen = true;
                    });
                  },
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(
                    height: '42px',
                    padding: EdgeInsets.symmetric(horizontal: '16px'),
                    radius: '12px',
                    position: Position.relative,
                    border: Border.all(color: '#4f46e5', width: 1.5),
                    color: '#4f46e5',
                    fontWeight: 700,
                  ),
                  child: Row(
                    dartStyle: const DartStyle(gap: '8px', alignItems: AlignItems.center),
                    children: [
                      Icon(Icons.shoppingCart, size: 18),
                      Text.span('Cart'),
                      if (cartCount > 0)
                        Container(
                          dartStyle: const DartStyle(
                            padding: EdgeInsets.symmetric(horizontal: '6px', vertical: '2px'),
                            radius: '8px',
                            background: '#ef4444',
                            color: Colors.white,
                            fontSize: '11px',
                            fontWeight: 800,
                          ),
                          child: '$cartCount',
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  View _hero() {
    return Container(
      style: const {'border-bottom': '1px solid #f1f5f9'},
      dartStyle: const DartStyle(
        background: 'linear-gradient(180deg, #ffffff 0%, #f8fafc 100%)',
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto'),
            padding: EdgeInsets.only(top: '48px', right: '24px', bottom: '40px', left: '24px'),
            display: Display.grid,
            gridTemplateColumns: 'minmax(0, 1.2fr) minmax(320px, 0.8fr)',
            gap: '40px',
            alignItems: AlignItems.center,
          ),
          children: [
            Column(
              children: [
                StatusBadge(label: 'Modern Commerce Experience', tone: Tone.info),
                Text.h1(
                  headline,
                  dartStyle: const DartStyle(
                    margin: EdgeInsets.only(top: '18px', bottom: '16px'),
                    fontSize: '48px',
                    lineHeight: 1.1,
                    fontWeight: 800,
                    letterSpacing: '-0.03em',
                  ),
                ),
                Text.p(
                  subtitle,
                  dartStyle: const DartStyle(
                    maxWidth: '640px',
                    margin: EdgeInsets.only(bottom: '24px'),
                    color: '#64748b',
                    fontSize: '16px',
                    lineHeight: 1.6,
                  ),
                ),
                Row(
                  dartStyle: const DartStyle(gap: '8px', flexWrap: FlexWrap.wrap),
                  children: [
                    for (final feature in features)
                      StatusBadge(label: feature, tone: Tone.neutral),
                  ],
                ),
              ],
            ),
            // Coupon Codes Board Card
            Container(
              dartStyle: const DartStyle(
                padding: EdgeInsets.all('24px'),
                radius: '20px',
                background: '#ffffff',
                border: Border.all(color: '#e2e8f0'),
                shadow: '0 10px 15px -3px rgba(0, 0, 0, 0.05)',
              ),
              children: [
                Row(
                  dartStyle: const DartStyle(gap: '8px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '12px')),
                  children: [
                    Icon(Icons.sparkles, size: 20, color: '#f59e0b'),
                    Text.strong('Active Discount Coupons', dartStyle: const DartStyle(fontSize: '16px')),
                  ],
                ),
                Text.p(
                  'Copy these codes and apply them in the shopping cart to unlock dynamic discounts.',
                  dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', margin: EdgeInsets.only(bottom: '16px')),
                ),
                Container(
                  dartStyle: const DartStyle(
                    padding: EdgeInsets.all('12px'),
                    radius: '12px',
                    background: '#f8fafc',
                    border: Border.all(color: '#f1f5f9'),
                    margin: EdgeInsets.only(bottom: '12px'),
                    display: Display.flex,
                    justifyContent: JustifyContent.between,
                    alignItems: AlignItems.center,
                  ),
                  children: [
                    Column(
                      children: [
                        Text.strong('FLINT20', dartStyle: const DartStyle(color: '#4f46e5', fontSize: '15px')),
                        Text.span('Get 20% off entire order', dartStyle: const DartStyle(fontSize: '12px', color: '#64748b')),
                      ],
                    ),
                    StatusBadge(label: 'Save 20%', tone: Tone.success),
                  ],
                ),
                Container(
                  dartStyle: const DartStyle(
                    padding: EdgeInsets.all('12px'),
                    radius: '12px',
                    background: '#f8fafc',
                    border: Border.all(color: '#f1f5f9'),
                    display: Display.flex,
                    justifyContent: JustifyContent.between,
                    alignItems: AlignItems.center,
                  ),
                  children: [
                    Column(
                      children: [
                        Text.strong('WELCOME10', dartStyle: const DartStyle(color: '#4f46e5', fontSize: '15px')),
                        Text.span('Get 10% off entire order', dartStyle: const DartStyle(fontSize: '12px', color: '#64748b')),
                      ],
                    ),
                    StatusBadge(label: 'Save 10%', tone: Tone.success),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  View _catalog() {
    final filtered = products.where((p) {
      if (activeCategory.isNotEmpty && p['category']?.toLowerCase() != activeCategory.toLowerCase()) {
        return false;
      }
      if (searchQuery.isNotEmpty && !p['name']!.toLowerCase().contains(searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    // Client-side sorting fallback for instant user response
    if (sortBy == 'price_asc') {
      filtered.sort((a, b) => (double.tryParse(a['price'] ?? '0') ?? 0.0)
          .compareTo(double.tryParse(b['price'] ?? '0') ?? 0.0));
    } else if (sortBy == 'price_desc') {
      filtered.sort((a, b) => (double.tryParse(b['price'] ?? '0') ?? 0.0)
          .compareTo(double.tryParse(a['price'] ?? '0') ?? 0.0));
    } else if (sortBy == 'rating_desc') {
      filtered.sort((a, b) => (double.tryParse(b['rating'] ?? '0') ?? 0.0)
          .compareTo(double.tryParse(a['rating'] ?? '0') ?? 0.0));
    } else if (sortBy == 'name_asc') {
      filtered.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
    }

    return Container(
      dartStyle: const DartStyle(
        maxWidth: '1200px',
        margin: EdgeInsets.symmetric(horizontal: 'auto'),
        padding: EdgeInsets.symmetric(horizontal: '24px', vertical: '36px'),
      ),
      children: [
        // Filter bar
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
            gap: '24px',
            margin: EdgeInsets.only(bottom: '24px'),
          ),
          children: [
            // Category pills
            Row(
              dartStyle: const DartStyle(gap: '8px'),
              children: [
                _categoryPill('All', ''),
                for (final cat in categories)
                  _categoryPill(cat['name']!, cat['slug']!),
              ],
            ),
            // Search & Sort Controls
            Row(
              dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center),
              children: [
                Container(
                  dartStyle: const DartStyle(
                    height: '40px',
                    radius: '10px',
                    border: Border.all(color: '#cbd5e1'),
                    background: '#ffffff',
                  ),
                  children: [
                    FlintElement(
                      'select',
                      props: {
                        'value': sortBy,
                        'onchange': (e) {
                          final val = (e as dynamic).target.value.toString();
                          navigation.assign('/store?category=$activeCategory&sort=$val&search=$searchQuery');
                        },
                        'style': {
                          'height': '100%',
                          'border': 'none',
                          'outline': 'none',
                          'background': 'transparent',
                          'font-size': '14px',
                          'color': '#475569',
                          'font-weight': '600',
                          'padding': '0 12px',
                          'cursor': 'pointer',
                        }
                      },
                      children: [
                        FlintElement('option', props: {'value': 'featured'}, children: [FlintText('Featured')]),
                        FlintElement('option', props: {'value': 'price_asc'}, children: [FlintText('Price: Low to High')]),
                        FlintElement('option', props: {'value': 'price_desc'}, children: [FlintText('Price: High to Low')]),
                        FlintElement('option', props: {'value': 'rating_desc'}, children: [FlintText('Customer Rating')]),
                        FlintElement('option', props: {'value': 'name_asc'}, children: [FlintText('Name: A-Z')]),
                      ],
                    ),
                  ],
                ),
                Container(
                  dartStyle: const DartStyle(width: '240px', position: Position.relative),
                  children: [
                    TextField(
                      name: 'search',
                      placeholder: 'Search products...',
                      value: searchQuery,
                      onChanged: (e) {
                        setState(() {
                          searchQuery = (e as dynamic).target.value.toString();
                        });
                      },
                      inputDartStyle: const DartStyle(
                        height: '40px',
                        width: '100%',
                        padding: EdgeInsets.only(left: '36px', right: '16px'),
                        radius: '10px',
                        border: Border.all(color: '#cbd5e1'),
                        background: '#ffffff',
                        fontSize: '14px',
                      ),
                    ),
                    Container(
                      dartStyle: const DartStyle(
                        position: Position.absolute,
                        left: '12px',
                        top: '11px',
                        color: '#94a3b8',
                      ),
                      children: [
                        Icon(Icons.search, size: 16),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        // Product Cards Grid
        if (filtered.isEmpty)
          Container(
            dartStyle: const DartStyle(
              padding: EdgeInsets.symmetric(vertical: '64px'),
              display: Display.flex,
              flexDirection: FlexDirection.column,
              alignItems: AlignItems.center,
            ),
            children: [
              Text.strong('No products found', dartStyle: const DartStyle(fontSize: '18px')),
              Text.p('Try adjusting your search query or category filter.', dartStyle: const DartStyle(color: '#64748b', margin: EdgeInsets.only(top: '8px'))),
            ],
          )
        else
          Container(
            dartStyle: const DartStyle(
              display: Display.grid,
              gridTemplateColumns: 'repeat(auto-fill, minmax(280px, 1fr))',
              gap: '24px',
            ),
            children: [
              for (final product in filtered) _productCard(product),
            ],
          ),
      ],
    );
  }

  View _categoryPill(String label, String slug) {
    final isSelected = activeCategory == slug;
    return Button(
      child: label,
      onPressed: (_) {
        navigation.assign('/store?category=$slug&sort=$sortBy&search=$searchQuery');
      },
      variant: isSelected ? ButtonVariant.solid : ButtonVariant.outline,
      dartStyle: DartStyle(
        height: '38px',
        padding: const EdgeInsets.symmetric(horizontal: '16px'),
        radius: '999px',
        background: isSelected ? '#4f46e5' : '#ffffff',
        color: isSelected ? Colors.white : '#475569',
        border: Border.all(color: isSelected ? 'transparent' : '#cbd5e1', width: 1),
        fontWeight: 600,
        fontSize: '13px',
      ),
    );
  }

  View _productCard(Map<String, String> product) {
    final name = product['name'] ?? '';
    final slug = product['slug'] ?? '';
    final categoryName = product['category'] ?? '';
    final priceVal = double.tryParse(product['price'] ?? '') ?? 0.0;
    final ratingVal = double.tryParse(product['rating'] ?? '') ?? 5.0;
    final imageUrl = product['image_url'] ?? '/assets/images/arc_everyday_backpack.png';
    final inventory = int.tryParse(product['inventory'] ?? '') ?? 0;

    return Container(
      dartStyle: const DartStyle(
        background: '#ffffff',
        radius: '16px',
        border: Border.all(color: '#e2e8f0'),
        overflow: Overflow.hidden,
        shadow: '0 4px 6px -1px rgba(0, 0, 0, 0.05)',
        display: Display.flex,
        flexDirection: FlexDirection.column,
      ),
      style: const {
        'transition': 'transform 0.2s ease, box-shadow 0.2s ease',
        'hover': {
          'transform': 'translateY(-4px)',
          'box-shadow': '0 12px 20px -3px rgba(0, 0, 0, 0.1)',
        }
      },
      children: [
        // Card Image (Linked)
        Link(
          href: '/store/products/$slug',
          child: Container(
            dartStyle: const DartStyle(
              height: '200px',
              width: '100%',
              background: '#f8fafc',
              display: Display.flex,
              alignItems: AlignItems.center,
              justifyContent: JustifyContent.center,
              position: Position.relative,
            ),
            children: [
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
              Container(
                dartStyle: const DartStyle(
                  position: Position.absolute,
                  top: '12px',
                  left: '12px',
                ),
                children: [
                  StatusBadge(label: categoryName, tone: Tone.neutral),
                ],
              ),
            ],
          ),
        ),

        // Card Content
        Container(
          dartStyle: const DartStyle(
            padding: EdgeInsets.all('16px'),
            display: Display.flex,
            flexDirection: FlexDirection.column,
            flex: 1,
          ),
          children: [
            // Rating
            Row(
              dartStyle: const DartStyle(gap: '4px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '8px')),
              children: [
                Icon(Icons.star, size: 14, color: '#f59e0b'),
                Text.span(
                  ratingVal.toString(),
                  dartStyle: const DartStyle(fontSize: '12px', fontWeight: 700, color: '#475569'),
                ),
              ],
            ),
            // Title (Linked)
            Link(
              href: '/store/products/$slug',
              child: Text.strong(
                name,
                dartStyle: const DartStyle(
                  fontSize: '16px',
                  fontWeight: 700,
                  margin: EdgeInsets.only(bottom: '6px'),
                  color: '#0f172a',
                ),
              ),
            ),
            Container(dartStyle: const DartStyle(flex: 1)),
            // Stock Indicator
            Text.p(
              inventory > 0 ? '$inventory left in stock' : 'Out of stock',
              dartStyle: DartStyle(
                fontSize: '12px',
                color: inventory > 0 ? '#10b981' : '#ef4444',
                fontWeight: 600,
                margin: const EdgeInsets.only(bottom: '12px'),
              ),
            ),
            // Footer Price & CTA
            Row(
              dartStyle: const DartStyle(
                display: Display.flex,
                justifyContent: JustifyContent.between,
                alignItems: AlignItems.center,
              ),
              children: [
                Text.strong(
                  '\$${priceVal.toStringAsFixed(2)}',
                  dartStyle: const DartStyle(fontSize: '18px', fontWeight: 800, color: '#0f172a'),
                ),
                Row(
                  dartStyle: const DartStyle(gap: '8px', alignItems: AlignItems.center),
                  children: [
                    Button(
                      onPressed: (_) => toggleWishlist(product['id']?.toString() ?? ''),
                      variant: ButtonVariant.outline,
                      dartStyle: const DartStyle(
                        width: '36px',
                        height: '36px',
                        padding: EdgeInsets.all(0),
                        radius: '10px',
                        border: Border.all(color: '#e2e8f0'),
                        background: '#ffffff',
                        cursor: Cursor.pointer,
                        display: Display.flex,
                        alignItems: AlignItems.center,
                        justifyContent: JustifyContent.center,
                      ),
                      child: Icon(
                        Icons.heart,
                        color: (customerSession.isLoggedIn &&
                                customerSession.user['wishlist'] is List &&
                                (customerSession.user['wishlist'] as List).contains(product['id']))
                            ? '#ef4444'
                            : '#64748b',
                        size: 16,
                        style: (customerSession.isLoggedIn &&
                                customerSession.user['wishlist'] is List &&
                                (customerSession.user['wishlist'] as List).contains(product['id']))
                            ? const {'fill': '#ef4444'}
                            : const {'fill': 'none'},
                      ),
                    ),
                    Button(
                      onPressed: inventory > 0 ? (_) => addToCart(product) : null,
                      variant: ButtonVariant.solid,
                      dartStyle: DartStyle(
                        height: '36px',
                        padding: const EdgeInsets.symmetric(horizontal: '12px'),
                        radius: '10px',
                        background: inventory > 0 ? '#4f46e5' : '#94a3b8',
                        color: Colors.white,
                        fontWeight: 700,
                        fontSize: '13px',
                        cursor: inventory > 0 ? Cursor.pointer : Cursor.notAllowed,
                      ),
                      child: Row(
                        dartStyle: const DartStyle(gap: '6px', alignItems: AlignItems.center),
                        children: [
                          Icon(Icons.plus, size: 14),
                          Text.span('Add'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  View _cartDrawer() {
    return Drawer(
      open: isCartOpen,
      title: 'Your Shopping Cart',
      onClose: (_) {
        setState(() {
          isCartOpen = false;
        });
      },
      child: Container(
        dartStyle: const DartStyle(
          display: Display.flex,
          flexDirection: FlexDirection.column,
          minHeight: '100%',
        ),
        children: [
          if (cart.isEmpty)
            Container(
              dartStyle: const DartStyle(
                padding: EdgeInsets.symmetric(vertical: '64px'),
                display: Display.flex,
                flexDirection: FlexDirection.column,
                alignItems: AlignItems.center,
              ),
              children: [
                Icon(Icons.shoppingCart, size: 48, color: '#94a3b8'),
                Text.strong('Your cart is empty', dartStyle: const DartStyle(fontSize: '16px', margin: EdgeInsets.only(top: '16px'))),
                Text.p('Add products from the catalog to see them here.', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px', margin: EdgeInsets.only(top: '6px'))),
                Button(
                  child: 'Continue Shopping',
                  onPressed: (_) {
                    setState(() {
                      isCartOpen = false;
                    });
                  },
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '20px'), height: '36px', radius: '10px'),
                )
              ],
            )
          else ...[
            // Cart Items List
            Column(
              children: [
                for (var i = 0; i < cart.length; i++) _cartItem(i, cart[i]),
              ],
            ),
            Container(
              style: const {'border-bottom': '1px solid #cbd5e1'},
              dartStyle: const DartStyle(
                margin: EdgeInsets.symmetric(vertical: '16px'),
              ),
            ),
            // Coupon Applying Field
            Column(
              children: [
                Row(
                  dartStyle: const DartStyle(gap: '8px', margin: EdgeInsets.only(bottom: '8px')),
                  children: [
                    Container(
                      dartStyle: const DartStyle(flex: 1),
                      children: [
                        TextField(
                          name: 'coupon',
                          placeholder: 'Enter Coupon (e.g. FLINT20)',
                          value: couponInput,
                          onChanged: (e) {
                            setState(() {
                              couponInput = (e as dynamic).target.value.toString();
                            });
                          },
                          inputDartStyle: const DartStyle(
                            height: '38px',
                            padding: EdgeInsets.symmetric(horizontal: '12px'),
                            radius: '8px',
                            border: Border.all(color: '#cbd5e1'),
                            fontSize: '13px',
                          ),
                        ),
                      ],
                    ),
                    Button(
                      child: 'Apply',
                      onPressed: (_) => applyCoupon(),
                      variant: ButtonVariant.solid,
                      dartStyle: const DartStyle(
                        height: '38px',
                        background: '#0f172a',
                        color: Colors.white,
                        radius: '8px',
                        fontWeight: 700,
                      ),
                    ),
                  ],
                ),
                if (couponError.isNotEmpty)
                  Text.p(couponError, dartStyle: const DartStyle(color: '#ef4444', fontSize: '12px', fontWeight: 600, margin: EdgeInsets.all(0))),
                if (couponSuccess.isNotEmpty)
                  Text.p(couponSuccess, dartStyle: const DartStyle(color: '#10b981', fontSize: '12px', fontWeight: 600, margin: EdgeInsets.all(0))),
              ],
            ),
            Container(
              style: const {'border-bottom': '1px solid #cbd5e1'},
              dartStyle: const DartStyle(
                margin: EdgeInsets.symmetric(vertical: '16px'),
              ),
            ),
            // Calculation Summary
            Column(
              children: [
                _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
                if (discountAmount > 0)
                  _summaryRow(
                    'Discount (${appliedCouponCode})',
                    '-\$${discountAmount.toStringAsFixed(2)}',
                    color: '#ef4444',
                  ),
                _summaryRow('Total', '\$${grandTotal.toStringAsFixed(2)}', isBold: true),
              ],
            ),
            Container(
              dartStyle: const DartStyle(
                margin: EdgeInsets.only(top: '24px'),
                display: Display.grid,
                gap: '10px',
              ),
              children: [
                Button(
                  child: 'Proceed to Checkout',
                  onPressed: (_) {
                    setState(() {
                      isCartOpen = false;
                      isCheckoutOpen = true;
                    });
                  },
                  variant: ButtonVariant.solid,
                  dartStyle: const DartStyle(
                    height: '46px',
                    radius: '12px',
                    background: '#4f46e5',
                    color: Colors.white,
                    fontWeight: 700,
                  ),
                ),
                Button(
                  child: 'Continue Shopping',
                  onPressed: (_) {
                    setState(() {
                      isCartOpen = false;
                    });
                  },
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(
                    height: '46px',
                    radius: '12px',
                    color: '#475569',
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  View _cartItem(int index, Map<String, dynamic> item) {
    final p = item['product'] as Map<String, dynamic>;
    final qty = item['quantity'] as int;
    final name = p['name']?.toString() ?? '';
    final priceVal = double.tryParse(p['price']?.toString() ?? '') ?? 0.0;

    return Container(
      style: const {'border-bottom': '1px solid #f1f5f9'},
      dartStyle: const DartStyle(
        padding: EdgeInsets.symmetric(vertical: '12px'),
      ),
      children: [
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.start,
          ),
          children: [
            Column(
              children: [
                Text.strong(name, dartStyle: const DartStyle(fontSize: '14px')),
                Text.p('\$${priceVal.toStringAsFixed(2)} each', dartStyle: const DartStyle(color: '#64748b', fontSize: '12px', margin: EdgeInsets.only(top: '4px'))),
              ],
            ),
            Button(
              onPressed: (_) => removeFromCart(index),
              variant: ButtonVariant.ghost,
              dartStyle: const DartStyle(color: '#ef4444', padding: EdgeInsets.all('4px')),
              child: Icon(Icons.trash, size: 16),
            ),
          ],
        ),
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
            margin: EdgeInsets.only(top: '10px'),
          ),
          children: [
            Row(
              dartStyle: const DartStyle(gap: '4px', alignItems: AlignItems.center),
              children: [
                Button(
                  onPressed: (_) => decrementQuantity(index),
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(width: '26px', height: '26px', padding: EdgeInsets.all(0), radius: '6px'),
                  child: Icon(Icons.minus, size: 10),
                ),
                Text.span(
                  qty.toString(),
                  dartStyle: const DartStyle(fontSize: '14px', fontWeight: 700, padding: EdgeInsets.symmetric(horizontal: '8px')),
                ),
                Button(
                  onPressed: (_) => incrementQuantity(index),
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(width: '26px', height: '26px', padding: EdgeInsets.all(0), radius: '6px'),
                  child: Icon(Icons.plus, size: 10),
                ),
              ],
            ),
            Text.strong(
              '\$${(priceVal * qty).toStringAsFixed(2)}',
              dartStyle: const DartStyle(fontSize: '14px', color: '#0f172a'),
            ),
          ],
        ),
      ],
    );
  }

  View _summaryRow(String label, String value, {bool isBold = false, String color = '#0f172a'}) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.symmetric(vertical: '6px'),
        display: Display.flex,
        justifyContent: JustifyContent.between,
      ),
      children: [
        Text.span(label, dartStyle: DartStyle(fontSize: '14px', color: '#475569', fontWeight: isBold ? 800 : 400)),
        Text.span(value, dartStyle: DartStyle(fontSize: isBold ? '16px' : '14px', color: color, fontWeight: 800)),
      ],
    );
  }

  View _checkoutModal() {
    return Modal(
      open: isCheckoutOpen,
      title: 'Checkout Confirmation',
      onClose: (_) {
        setState(() {
          isCheckoutOpen = false;
        });
      },
      child: Form(
        onSubmit: handleCheckout,
        children: [
          Text.p(
            'Complete your details to place the order. We will submit it to our secure back-end API.',
            dartStyle: const DartStyle(color: '#64748b', fontSize: '14px', margin: EdgeInsets.only(bottom: '20px')),
          ),
          TextField(
            label: 'Full Name',
            name: 'name',
            controller: checkoutForm.controller('name'),
            placeholder: 'Jane Doe',
            required: true,
            dartStyle: const DartStyle(display: Display.grid, gap: '6px', margin: EdgeInsets.only(bottom: '16px')),
            inputDartStyle: _modalInputStyle,
          ),
          TextField(
            label: 'Email Address',
            name: 'email',
            controller: checkoutForm.controller('email'),
            placeholder: 'jane@example.com',
            type: 'email',
            required: true,
            dartStyle: const DartStyle(display: Display.grid, gap: '6px', margin: EdgeInsets.only(bottom: '16px')),
            inputDartStyle: _modalInputStyle,
          ),
          TextField(
            label: 'Shipping Address',
            name: 'address',
            controller: checkoutForm.controller('address'),
            placeholder: '123 Main St, City, Country',
            required: true,
            dartStyle: const DartStyle(display: Display.grid, gap: '6px', margin: EdgeInsets.only(bottom: '24px')),
            inputDartStyle: _modalInputStyle,
          ),
          Row(
            dartStyle: const DartStyle(
              display: Display.flex,
              justifyContent: JustifyContent.end,
              gap: '12px',
            ),
            children: [
              Button(
                child: 'Cancel',
                onPressed: (_) {
                  setState(() {
                    isCheckoutOpen = false;
                  });
                },
                variant: ButtonVariant.outline,
                dartStyle: const DartStyle(height: '42px', radius: '10px'),
              ),
              Button(
                child: isSubmittingCheckout ? 'Placing Order...' : 'Place Order (\$${grandTotal.toStringAsFixed(2)})',
                loading: isSubmittingCheckout,
                variant: ButtonVariant.solid,
                dartStyle: const DartStyle(
                  height: '42px',
                  radius: '10px',
                  background: '#4f46e5',
                  color: Colors.white,
                  fontWeight: 700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  View _successModal() {
    final hasSuccess = checkoutSuccessMessage.isNotEmpty;
    return Modal(
      open: hasSuccess,
      title: 'Order Placed!',
      onClose: (_) {
        setState(() {
          checkoutSuccessMessage = '';
        });
      },
      child: Column(
        dartStyle: const DartStyle(
          alignItems: AlignItems.center,
          padding: EdgeInsets.symmetric(vertical: '16px'),
        ),
        children: [
          Container(
            dartStyle: const DartStyle(
              width: '64px',
              height: '64px',
              radius: '32px',
              background: '#d1fae5',
              display: Display.flex,
              alignItems: AlignItems.center,
              justifyContent: JustifyContent.center,
              color: '#059669',
              margin: EdgeInsets.only(bottom: '20px'),
            ),
            children: [
              Icon(Icons.checkCircle, size: 36),
            ],
          ),
          Text.h2(
            'Thank You for Your Order!',
            dartStyle: const DartStyle(
              fontSize: '22px',
              fontWeight: 800,
              margin: EdgeInsets.only(bottom: '8px'),
            ),
          ),
          Text.p(
            'Your order has been registered successfully with number:',
            dartStyle: const DartStyle(color: '#64748b', fontSize: '14px', margin: EdgeInsets.all(0)),
          ),
          Container(
            dartStyle: const DartStyle(
              margin: EdgeInsets.symmetric(vertical: '16px'),
              padding: EdgeInsets.symmetric(horizontal: '16px', vertical: '8px'),
              background: '#f1f5f9',
              radius: '8px',
              border: Border.all(color: '#cbd5e1'),
            ),
            children: [
              Text.strong(
                checkoutSuccessMessage,
                dartStyle: const DartStyle(fontSize: '18px', color: '#0f172a', letterSpacing: '0.05em'),
              ),
            ],
          ),
          Text.p(
            'Navigate to the Admin Panel dashboard and click "Refresh" to see this order instantly.',
            dartStyle: const DartStyle(color: '#64748b', fontSize: '13px', textAlign: TextAlign.center, lineHeight: 1.5, margin: EdgeInsets.only(bottom: '24px')),
          ),
          Button(
            child: 'Continue Shopping',
            onPressed: (_) {
              setState(() {
                checkoutSuccessMessage = '';
              });
            },
            variant: ButtonVariant.solid,
            dartStyle: const DartStyle(
              height: '44px',
              width: '100%',
              radius: '10px',
              background: '#4f46e5',
              color: Colors.white,
              fontWeight: 700,
            ),
          ),
        ],
      ),
    );
  }

  DartStyle get _modalInputStyle => const DartStyle(
        height: '42px',
        width: '100%',
        padding: EdgeInsets.symmetric(horizontal: '12px'),
        radius: '8px',
        border: Border.all(color: '#cbd5e1'),
        background: '#ffffff',
        fontSize: '14px',
      );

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
