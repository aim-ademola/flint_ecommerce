import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';
import 'package:flint_commerce_starter/ui/components/shared/chat_widget.dart';

class ProductDetailPage extends StatefulComponent {
  ProductDetailPage(this._props);

  final Map<String, dynamic> _props;
  Map<String, dynamic> get props => _props;

  String get brand => props['brand']?.toString() ?? 'Aura Luxe';
  Map<String, dynamic> get product => props['product'] is Map ? props['product'] as Map<String, dynamic> : const {};
  List<Map<String, String>> get products => _mapList('products');
  List<Map<String, String>> get categories => _mapList('categories');

  // --- Client-side State ---
  String activeTab = 'description';
  int selectedQty = 1;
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
  String checkoutName = '';
  String checkoutEmail = '';
  String checkoutAddress = '';
  bool isSubmittingCheckout = false;
  String checkoutSuccessMessage = '';

  @override
  void updateFrom(covariant ProductDetailPage next) {
    // Props update
  }

  @override
  void didMount() {
    if (customerSession.isLoggedIn) {
      final user = customerSession.user;
      setState(() {
        checkoutName = user['name']?.toString() ?? '';
        checkoutEmail = user['email']?.toString() ?? '';
        checkoutAddress = user['shippingAddress']?.toString() ?? '';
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
  void addToCart(Map<String, dynamic> product, int qty) {
    setState(() {
      final existingIndex = cart.indexWhere((item) => item['product']['id'] == product['id']);
      if (existingIndex >= 0) {
        cart[existingIndex]['quantity'] = (cart[existingIndex]['quantity'] as int) + qty;
      } else {
        cart.add({
          'product': product,
          'quantity': qty,
        });
      }
      isCartOpen = true; // Open drawer so user sees cart content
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

      final orderData = {
        'customerName': checkoutName,
        'customerEmail': checkoutEmail,
        'shippingAddress': checkoutAddress,
        'items': orderItems,
        'discount': discountAmount,
      };

      final payload = await CommerceApiClient.createOrder(orderData);
      final order = payload['data'];
      final orderNumber = order is Map ? order['number']?.toString() ?? 'FC-ORDER' : 'FC-ORDER';

      if (customerSession.isLoggedIn && checkoutAddress.isNotEmpty) {
        try {
          await CommerceApiClient.updateCustomerAddress(checkoutAddress);
          final user = Map<String, dynamic>.from(customerSession.user);
          user['shippingAddress'] = checkoutAddress;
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

  // --- Specs mappings ---
  String get specMaterials {
    final slug = product['slug']?.toString();
    if (slug == 'arc-everyday-backpack') return '1000D Cordura Nylon, YKK weather-resistant zippers, High-density EVA foam straps.';
    if (slug == 'focus-desk-lamp') return 'Solid American Oak base, Matte anodized aluminum arm, Warm LED source.';
    return 'Water-resistant ripstop polyester, elastic web loops, premium mesh compartments.';
  }

  String get specDimensions {
    final slug = product['slug']?.toString();
    if (slug == 'arc-everyday-backpack') return '18.5" x 12.0" x 6.5" (22L capacity)';
    if (slug == 'focus-desk-lamp') return '16.0" max height, 6.0" base diameter';
    return '9.5" x 6.0" x 3.5" (3.2L capacity)';
  }

  @override
  View build() {
    final name = product['name']?.toString() ?? '';
    final category = product['category']?.toString() ?? 'Lifestyle';
    final priceVal = double.tryParse(product['price']?.toString() ?? '') ?? 0.0;
    final ratingVal = double.tryParse(product['rating']?.toString() ?? '') ?? 5.0;
    final imageUrl = product['image_url']?.toString() ?? '';
    final inventory = int.tryParse(product['inventory']?.toString() ?? '') ?? 0;
    final description = product['description']?.toString() ?? '';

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
                Link(href: '/store', child: 'Store', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px')),
                Text.span('/', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px')),
                Text.span(category, dartStyle: const DartStyle(color: '#64748b', fontSize: '13px')),
                Text.span('/', dartStyle: const DartStyle(color: '#cbd5e1', fontSize: '13px')),
                Text.span(name, dartStyle: const DartStyle(color: '#0f172a', fontSize: '13px', fontWeight: 600)),
              ],
            ),
          ],
        ),

        // Main detail grid
        Container(
          dartStyle: const DartStyle(
            maxWidth: '1200px',
            margin: EdgeInsets.symmetric(horizontal: 'auto'),
            padding: EdgeInsets.symmetric(horizontal: '24px', vertical: '32px'),
            display: Display.grid,
            gridTemplateColumns: 'repeat(auto-fit, minmax(360px, 1fr))',
            gap: '48px',
          ),
          children: [
            // Left Column (Image & Ratings Box)
            Column(
              children: [
                Container(
                  dartStyle: const DartStyle(
                    width: '100%',
                    height: '420px',
                    radius: '24px',
                    background: '#ffffff',
                    border: Border.all(color: '#e2e8f0'),
                    shadow: '0 4px 6px -1px rgba(0, 0, 0, 0.05)',
                    display: Display.flex,
                    alignItems: AlignItems.center,
                    justifyContent: JustifyContent.center,
                    overflow: Overflow.hidden,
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
                // Review Distribution Box
                Container(
                  dartStyle: const DartStyle(
                    margin: EdgeInsets.only(top: '28px'),
                    padding: EdgeInsets.all('24px'),
                    radius: '20px',
                    background: '#ffffff',
                    border: Border.all(color: '#e2e8f0'),
                  ),
                  children: [
                    Text.strong('Customer Reviews', dartStyle: const DartStyle(fontSize: '16px', fontWeight: 700)),
                    Row(
                      dartStyle: const DartStyle(gap: '16px', alignItems: AlignItems.center, margin: EdgeInsets.only(top: '16px', bottom: '20px')),
                      children: [
                        Text.span(
                          ratingVal.toString(),
                          dartStyle: const DartStyle(fontSize: '44px', fontWeight: 800, color: '#0f172a', letterSpacing: '-0.02em'),
                        ),
                        Column(
                          children: [
                            Row(
                              dartStyle: const DartStyle(gap: '2px'),
                              children: [
                                for (var i = 0; i < 5; i++)
                                  Icon(
                                    Icons.star,
                                    size: 16,
                                    color: i < ratingVal.round() ? '#f59e0b' : '#cbd5e1',
                                  ),
                              ],
                            ),
                            Text.span('Based on 48 reviews', dartStyle: const DartStyle(fontSize: '12px', color: '#64748b', margin: EdgeInsets.only(top: '4px'))),
                          ],
                        ),
                      ],
                    ),
                    _ratingBar(5, 82),
                    _ratingBar(4, 12),
                    _ratingBar(3, 4),
                    _ratingBar(2, 2),
                    _ratingBar(1, 0),
                  ],
                ),
              ],
            ),

            // Right Column (Product specs & action details)
            Column(
              children: [
                StatusBadge(label: category, tone: Tone.neutral),
                Text.h1(
                  name,
                  dartStyle: const DartStyle(
                    margin: EdgeInsets.only(top: '16px', bottom: '12px'),
                    fontSize: '36px',
                    fontWeight: 800,
                    letterSpacing: '-0.03em',
                  ),
                ),
                Row(
                  dartStyle: const DartStyle(gap: '8px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '20px')),
                  children: [
                    Row(
                      dartStyle: const DartStyle(gap: '2px'),
                      children: [
                        for (var i = 0; i < 5; i++)
                          Icon(
                            Icons.star,
                            size: 16,
                            color: i < ratingVal.round() ? '#f59e0b' : '#cbd5e1',
                          ),
                      ],
                    ),
                    Text.span('($ratingVal rating)', dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', fontWeight: 600)),
                  ],
                ),
                Text.strong(
                  '\$${priceVal.toStringAsFixed(2)}',
                  dartStyle: const DartStyle(fontSize: '28px', fontWeight: 800, color: '#4f46e5', margin: EdgeInsets.only(bottom: '18px')),
                ),
                Text.p(
                  description,
                  dartStyle: const DartStyle(fontSize: '15px', color: '#475569', lineHeight: 1.6, margin: EdgeInsets.only(bottom: '24px')),
                ),

                // Stock indicator
                Row(
                  dartStyle: const DartStyle(alignItems: AlignItems.center, gap: '8px', margin: EdgeInsets.only(bottom: '24px')),
                  children: [
                    Container(
                      dartStyle: DartStyle(
                        width: '10px',
                        height: '10px',
                        radius: '5px',
                        background: inventory > 0 ? '#10b981' : '#ef4444',
                      ),
                    ),
                    Text.span(
                      inventory > 0 ? 'In Stock ($inventory remaining)' : 'Out of Stock',
                      dartStyle: DartStyle(
                        fontSize: '14px',
                        fontWeight: 600,
                        color: inventory > 0 ? '#10b981' : '#ef4444',
                      ),
                    ),
                  ],
                ),

                // Quantity selector & Add to Cart button
                if (inventory > 0)
                  Row(
                    dartStyle: const DartStyle(gap: '16px', alignItems: AlignItems.center, margin: EdgeInsets.only(bottom: '32px')),
                    children: [
                      Container(
                        dartStyle: const DartStyle(
                          border: Border.all(color: '#cbd5e1'),
                          radius: '10px',
                          display: Display.flex,
                          alignItems: AlignItems.center,
                          background: '#ffffff',
                          padding: EdgeInsets.symmetric(horizontal: '4px'),
                        ),
                        children: [
                          Button(
                            child: Icon(Icons.minus, size: 12),
                            onPressed: selectedQty > 1 ? (_) => setState(() => selectedQty--) : null,
                            variant: ButtonVariant.ghost,
                            dartStyle: const DartStyle(width: '32px', height: '32px', padding: EdgeInsets.all(0)),
                          ),
                          Text.span(
                            selectedQty.toString(),
                            dartStyle: const DartStyle(fontSize: '15px', fontWeight: 700, padding: EdgeInsets.symmetric(horizontal: '12px')),
                          ),
                          Button(
                            child: Icon(Icons.plus, size: 12),
                            onPressed: selectedQty < inventory ? (_) => setState(() => selectedQty++) : null,
                            variant: ButtonVariant.ghost,
                            dartStyle: const DartStyle(width: '32px', height: '32px', padding: EdgeInsets.all(0)),
                          ),
                        ],
                      ),
                      Button(
                        child: 'Add to Cart',
                        onPressed: (_) => addToCart(product, selectedQty),
                        variant: ButtonVariant.solid,
                        dartStyle: const DartStyle(
                          height: '46px',
                          padding: EdgeInsets.symmetric(horizontal: '32px'),
                          radius: '12px',
                          background: '#4f46e5',
                          color: Colors.white,
                          fontWeight: 700,
                        ),
                      ),
                      Button(
                        child: Icon(
                          Icons.heart,
                          color: (customerSession.isLoggedIn &&
                                  customerSession.user['wishlist'] is List &&
                                  (customerSession.user['wishlist'] as List).contains(product['id']))
                              ? '#ef4444'
                              : '#64748b',
                          size: 20,
                          style: (customerSession.isLoggedIn &&
                                  customerSession.user['wishlist'] is List &&
                                  (customerSession.user['wishlist'] as List).contains(product['id']))
                              ? const {'fill': '#ef4444'}
                              : const {'fill': 'none'},
                        ),
                        onPressed: (_) => toggleWishlist(product['id']?.toString() ?? ''),
                        variant: ButtonVariant.outline,
                        dartStyle: const DartStyle(
                          height: '46px',
                          width: '46px',
                          padding: EdgeInsets.all(0),
                          radius: '12px',
                          border: Border.all(color: '#e2e8f0'),
                          background: '#ffffff',
                          cursor: Cursor.pointer,
                        ),
                      ),
                    ],
                  ),

                // Interactive Info Tabs
                Container(
                  style: const {'border-bottom': '1px solid #cbd5e1'},
                  dartStyle: const DartStyle(display: Display.flex, gap: '20px', margin: EdgeInsets.only(bottom: '20px')),
                  children: [
                    _tabButton('description', 'Description'),
                    _tabButton('specs', 'Specifications'),
                    _tabButton('shipping', 'Shipping & Care'),
                  ],
                ),
                _tabContent(),
              ],
            ),
          ],
        ),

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
              href: '/store',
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
                  child: 'Shop Catalog',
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
                      navigation.assign('/store');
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

  View _ratingBar(int stars, int percentage) {
    return Container(
      dartStyle: const DartStyle(display: Display.flex, alignItems: AlignItems.center, gap: '12px', margin: EdgeInsets.only(bottom: '8px')),
      children: [
        Text.span('$stars star', dartStyle: const DartStyle(fontSize: '13px', width: '40px', color: '#475569')),
        Container(
          dartStyle: const DartStyle(flex: 1, height: '8px', radius: '4px', background: '#f1f5f9', position: Position.relative),
          children: [
            Container(
              dartStyle: DartStyle(
                position: Position.absolute,
                left: 0,
                top: 0,
                bottom: 0,
                width: '$percentage%',
                radius: '4px',
                background: '#f59e0b',
              ),
            ),
          ],
        ),
        Text.span('$percentage%', dartStyle: const DartStyle(fontSize: '13px', width: '36px', textAlign: TextAlign.right, color: '#64748b')),
      ],
    );
  }

  View _tabButton(String key, String label) {
    final isSelected = activeTab == key;
    return Button(
      child: label,
      onPressed: (_) => setState(() => activeTab = key),
      variant: ButtonVariant.ghost,
      dartStyle: DartStyle(
        height: '40px',
        padding: const EdgeInsets.symmetric(horizontal: '8px'),
        color: isSelected ? '#4f46e5' : '#64748b',
        fontWeight: isSelected ? 700 : 500,
        fontSize: '14px',
      ),
      style: {
        'border-bottom': isSelected ? '2px solid #4f46e5' : '2px solid transparent',
        'border-radius': '0',
      },
    );
  }

  View _tabContent() {
    if (activeTab == 'specs') {
      return Column(
        dartStyle: const DartStyle(gap: '12px'),
        children: [
          _specRow('Materials', specMaterials),
          _specRow('Dimensions', specDimensions),
          _specRow('Model SKU', product['sku']?.toString() ?? 'FC-001'),
          _specRow('Warranty', '2-year limited hardware and craftsmanship warranty.'),
        ],
      );
    }

    if (activeTab == 'shipping') {
      return Column(
        dartStyle: const DartStyle(gap: '8px'),
        children: [
          Text.p(
            '🚚 Free Standard Shipping on all orders over \$50. Shipped via premium carbon-neutral carriers.',
            dartStyle: const DartStyle(fontSize: '14px', color: '#475569', lineHeight: 1.5, margin: EdgeInsets.all(0)),
          ),
          Text.p(
            '⏱️ Delivery timeframe is 2-5 business days for domestic orders.',
            dartStyle: const DartStyle(fontSize: '14px', color: '#475569', lineHeight: 1.5, margin: EdgeInsets.all(0)),
          ),
          Text.p(
            '🔄 Clean with dry/damp microfiber cloth only. Avoid contact with harsh industrial chemicals.',
            dartStyle: const DartStyle(fontSize: '14px', color: '#475569', lineHeight: 1.5, margin: EdgeInsets.all(0)),
          ),
        ],
      );
    }

    return Text.p(
      product['description']?.toString() ?? '',
      dartStyle: const DartStyle(fontSize: '14px', color: '#475569', lineHeight: 1.6, margin: EdgeInsets.all(0)),
    );
  }

  View _specRow(String label, String value) {
    return Row(
      style: const {'border-bottom': '1px solid #f1f5f9'},
      dartStyle: const DartStyle(
        display: Display.flex,
        justifyContent: JustifyContent.between,
        padding: EdgeInsets.symmetric(vertical: '8px'),
      ),
      children: [
        Text.span(label, dartStyle: const DartStyle(fontSize: '13px', color: '#64748b', fontWeight: 600)),
        Text.span(value, dartStyle: const DartStyle(fontSize: '13px', color: '#0f172a', fontWeight: 700)),
      ],
    );
  }

  View _cartDrawer() {
    return Drawer(
      open: isCartOpen,
      title: 'Your Shopping Cart',
      onClose: (_) => setState(() => isCartOpen = false),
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
                Text.p('Add products to see them here.', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px', margin: EdgeInsets.only(top: '6px'))),
                Button(
                  child: 'Continue Shopping',
                  onPressed: (_) => setState(() => isCartOpen = false),
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '20px'), height: '36px', radius: '10px'),
                )
              ],
            )
          else ...[
            Column(
              children: [
                for (var i = 0; i < cart.length; i++) _cartItem(i, cart[i]),
              ],
            ),
            Container(
              style: const {'border-bottom': '1px solid #cbd5e1'},
              dartStyle: const DartStyle(margin: EdgeInsets.symmetric(vertical: '16px')),
            ),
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
                          placeholder: 'Enter Coupon',
                          value: couponInput,
                          onChanged: (e) => setState(() => couponInput = (e as dynamic).target.value.toString()),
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
              dartStyle: const DartStyle(margin: EdgeInsets.symmetric(vertical: '16px')),
            ),
            Column(
              children: [
                _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
                if (discountAmount > 0)
                  _summaryRow('Discount ($appliedCouponCode)', '-\$${discountAmount.toStringAsFixed(2)}', color: '#ef4444'),
                _summaryRow('Total', '\$${grandTotal.toStringAsFixed(2)}', isBold: true),
              ],
            ),
            Container(
              dartStyle: const DartStyle(margin: EdgeInsets.only(top: '24px'), display: Display.grid, gap: '10px'),
              children: [
                Button(
                  child: 'Proceed to Checkout',
                  onPressed: (_) => setState(() {
                    isCartOpen = false;
                    isCheckoutOpen = true;
                  }),
                  variant: ButtonVariant.solid,
                  dartStyle: const DartStyle(height: '46px', radius: '12px', background: '#4f46e5', color: Colors.white, fontWeight: 700),
                ),
                Button(
                  child: 'Continue Shopping',
                  onPressed: (_) => setState(() => isCartOpen = false),
                  variant: ButtonVariant.outline,
                  dartStyle: const DartStyle(height: '46px', radius: '12px', color: '#475569'),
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
      dartStyle: const DartStyle(padding: EdgeInsets.symmetric(vertical: '12px')),
      children: [
        Row(
          dartStyle: const DartStyle(display: Display.flex, justifyContent: JustifyContent.between, alignItems: AlignItems.start),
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
          dartStyle: const DartStyle(display: Display.flex, justifyContent: JustifyContent.between, alignItems: AlignItems.center, margin: EdgeInsets.only(top: '10px')),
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
            Text.strong('\$${(priceVal * qty).toStringAsFixed(2)}', dartStyle: const DartStyle(fontSize: '14px', color: '#0f172a')),
          ],
        ),
      ],
    );
  }

  View _summaryRow(String label, String value, {bool isBold = false, String color = '#0f172a'}) {
    return Container(
      dartStyle: const DartStyle(padding: EdgeInsets.symmetric(vertical: '6px'), display: Display.flex, justifyContent: JustifyContent.between),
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
      onClose: (_) => setState(() => isCheckoutOpen = false),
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
            value: checkoutName,
            onChanged: (e) => checkoutName = (e as dynamic).target.value.toString(),
            placeholder: 'Jane Doe',
            required: true,
            dartStyle: const DartStyle(display: Display.grid, gap: '6px', margin: EdgeInsets.only(bottom: '16px')),
            inputDartStyle: _modalInputStyle,
          ),
          TextField(
            label: 'Email Address',
            name: 'email',
            value: checkoutEmail,
            onChanged: (e) => checkoutEmail = (e as dynamic).target.value.toString(),
            placeholder: 'jane@example.com',
            type: 'email',
            required: true,
            dartStyle: const DartStyle(display: Display.grid, gap: '6px', margin: EdgeInsets.only(bottom: '16px')),
            inputDartStyle: _modalInputStyle,
          ),
          TextField(
            label: 'Shipping Address',
            name: 'address',
            value: checkoutAddress,
            onChanged: (e) => checkoutAddress = (e as dynamic).target.value.toString(),
            placeholder: '123 Main St, City, Country',
            required: true,
            dartStyle: const DartStyle(display: Display.grid, gap: '6px', margin: EdgeInsets.only(bottom: '24px')),
            inputDartStyle: _modalInputStyle,
          ),
          Row(
            dartStyle: const DartStyle(display: Display.flex, justifyContent: JustifyContent.end, gap: '12px'),
            children: [
              Button(
                child: 'Cancel',
                onPressed: (_) => setState(() => isCheckoutOpen = false),
                variant: ButtonVariant.outline,
                dartStyle: const DartStyle(height: '42px', radius: '10px'),
              ),
              Button(
                child: isSubmittingCheckout ? 'Placing Order...' : 'Place Order (\$${grandTotal.toStringAsFixed(2)})',
                loading: isSubmittingCheckout,
                variant: ButtonVariant.solid,
                dartStyle: const DartStyle(height: '42px', radius: '10px', background: '#4f46e5', color: Colors.white, fontWeight: 700),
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
      onClose: (_) => setState(() => checkoutSuccessMessage = ''),
      child: Column(
        dartStyle: const DartStyle(alignItems: AlignItems.center, padding: EdgeInsets.symmetric(vertical: '16px')),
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
          Text.h2('Thank You for Your Order!', dartStyle: const DartStyle(fontSize: '22px', fontWeight: 800, margin: EdgeInsets.only(bottom: '8px'))),
          Text.p('Your order has been registered successfully with number:', dartStyle: const DartStyle(color: '#64748b', fontSize: '14px', margin: EdgeInsets.all(0))),
          Container(
            dartStyle: const DartStyle(margin: EdgeInsets.symmetric(vertical: '16px'), padding: EdgeInsets.symmetric(horizontal: '16px', vertical: '8px'), background: '#f1f5f9', radius: '8px', border: Border.all(color: '#cbd5e1')),
            children: [
              Text.strong(checkoutSuccessMessage, dartStyle: const DartStyle(fontSize: '18px', color: '#0f172a', letterSpacing: '0.05em')),
            ],
          ),
          Text.p('Navigate to the Admin Panel dashboard and click "Refresh" to see this order instantly.', dartStyle: const DartStyle(color: '#64748b', fontSize: '13px', textAlign: TextAlign.center, lineHeight: 1.5, margin: EdgeInsets.only(bottom: '24px'))),
          Button(
            child: 'Continue Shopping',
            onPressed: (_) => setState(() => checkoutSuccessMessage = ''),
            variant: ButtonVariant.solid,
            dartStyle: const DartStyle(height: '44px', width: '100%', radius: '10px', background: '#4f46e5', color: Colors.white, fontWeight: 700),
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
