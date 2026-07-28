import 'dart:convert';
import 'package:flint_dart/logs.dart';
import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
import 'package:flint_commerce_starter/ui/services/customer_session.dart';

class CustomerDashboardPage extends StatefulComponent {
  CustomerDashboardPage(this._props) {
    _dashboard = ResourceController<Map<String, dynamic>>(
      initialData: const {},
      loader: CommerceApiClient.customerDashboard,
    );
  }

  Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _dashboard;

  final FormController addressForm = useForm({'shippingAddress': ''});
  String addressStatus = '';
  bool addressSuccess = false;
  bool editingAddress = false;
  Map<String, String>? selectedOrder;

  @override
  void didMount() {
    // Guard: if no session, redirect to login
    final session = customerSession.user;
    if (session == null || session.isEmpty) {
      navigation.assign('/customer/login');
      return;
    }
    _dashboard.refresh(silent: false);
  }

  @override
  void willUnmount() {
    _dashboard.dispose();
  }

  Future<void> toggleWishlist(String productId) async {
    try {
      final res = await CommerceApiClient.toggleWishlist(productId);
      if (res['status'] == 'success') {
        final user = Map<String, dynamic>.from(customerSession.user);
        user['wishlist'] = res['wishlist'];
        customerSession.updateUser(user);
        _dashboard.refresh(silent: true);
      }
    } catch (_) {}
  }

  Future<void> saveAddress(Object event) async {
    FlintEvent.preventDefault(event);
    setState(() {
      addressStatus = '';
    });
    try {
      await CommerceApiClient.updateCustomerAddress(
        addressForm.data['shippingAddress']?.toString() ?? '',
      );
      setState(() {
        addressStatus = 'Address updated successfully.';
        addressSuccess = true;
        editingAddress = false;
      });
      _dashboard.refresh(silent: true);
    } catch (_) {
      setState(() {
        addressStatus = 'Could not update address.';
        addressSuccess = false;
      });
    }
  }

  void signOut() {
    customerSession.clear();
    navigation.assign('/customer/login');
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_dashboard, (snapshot) {
      final isLoading = snapshot.isLoading;

      // Pull user from API response or fall back to session
      final apiUser = snapshot.data?['user'];
      final sessionUser = customerSession.user ?? {};
      final user = apiUser is Map
          ? {
              ...sessionUser,
              ...apiUser.map((k, v) => MapEntry(k.toString(), v))
            }
          : sessionUser;

      final userName = user['name']?.toString() ?? 'Customer';
      final userEmail = user['email']?.toString() ?? '';
      final shippingAddress = user['shippingAddress']?.toString() ?? '';

      final rawOrders = snapshot.data?['orders'];
      final orders = rawOrders is List
          ? rawOrders.whereType<Map>().map((o) {
              return {
                for (final e in o.entries)
                  e.key.toString(): e.value?.toString() ?? ''
              };
            }).toList()
          : <Map<String, String>>[];

      final rawWishlist = snapshot.data?['wishlist'];
      final wishlist = rawWishlist is List
          ? rawWishlist.whereType<Map>().map((p) {
              return {
                for (final e in p.entries)
                  e.key.toString(): e.value?.toString() ?? ''
              };
            }).toList()
          : <Map<String, String>>[];

      // Compute a quick lifetime spend
      final lifetimeSpend = orders.fold<double>(
        0.0,
        (sum, o) => sum + (double.tryParse(o['total'] ?? '0') ?? 0.0),
      );

      return Container(
        props: const {'role': 'main'},
        dartStyle: const DartStyle(
          minHeight: '100vh',
          background: '#f8fafc',
          color: '#0f172a',
        ),
        children: [
          // ── Top navigation bar ─────────────────────────────────────────
          Container(
            dartStyle: const DartStyle(
              background: '#ffffff',
              padding: EdgeInsets.symmetric(horizontal: '32px', vertical: '0'),
              display: Display.flex,
              alignItems: AlignItems.center,
              justifyContent: JustifyContent.between,
              height: '64px',
              position: Position.sticky,
              top: '0',
              zIndex: 50,
            ),
            style: const {
              'border-bottom': '1px solid #e2e8f0',
            },
            children: [
              Row(
                dartStyle: const DartStyle(
                  gap: '10px',
                  alignItems: AlignItems.center,
                ),
                children: [
                  Container(
                    dartStyle: const DartStyle(
                      width: '28px',
                      height: '28px',
                      radius: '8px',
                      background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                    ),
                  ),
                  Text.strong(
                    'Aura Luxe',
                    dartStyle: const DartStyle(
                      fontSize: '17px',
                      color: '#0f172a',
                    ),
                  ),
                ],
              ),
              Row(
                dartStyle:
                    const DartStyle(gap: '16px', alignItems: AlignItems.center),
                children: [
                  Link(
                    href: '/store',
                    child: 'Shop',
                    dartStyle: const DartStyle(
                        color: '#475569', fontSize: '14px', fontWeight: 600),
                  ),
                  Link(
                    href: '/blogs',
                    child: 'Journal',
                    dartStyle: const DartStyle(
                        color: '#475569', fontSize: '14px', fontWeight: 600),
                  ),
                  Button(
                    child: 'Sign Out',
                    onPressed: (_) => signOut(),
                    variant: ButtonVariant.outline,
                    tone: Tone.neutral,
                    dartStyle:
                        const DartStyle(fontSize: '13px', height: '36px'),
                  ),
                ],
              ),
            ],
          ),

          // ── Page body ──────────────────────────────────────────────────
          Container(
            dartStyle: const DartStyle(
              maxWidth: '960px',
              margin: EdgeInsets.symmetric(horizontal: 'auto', vertical: '0'),
              padding:
                  EdgeInsets.symmetric(horizontal: '24px', vertical: '40px'),
              display: Display.grid,
              gap: '28px',
            ),
            children: [
              // Page heading
              Row(
                dartStyle: const DartStyle(
                  display: Display.flex,
                  justifyContent: JustifyContent.between,
                  alignItems: AlignItems.center,
                ),
                children: [
                  Column(
                    children: [
                      Text.h1(
                        'My Account',
                        dartStyle: const DartStyle(
                          fontSize: '30px',
                          fontWeight: 800,
                          color: '#0f172a',
                          margin: EdgeInsets.only(bottom: '4px'),
                        ),
                      ),
                      Text.p(
                        'Manage your profile, orders and preferences',
                        dartStyle: const DartStyle(
                          fontSize: '15px',
                          color: '#64748b',
                          margin: EdgeInsets.all(0),
                        ),
                      ),
                    ],
                  ),
                  if (isLoading)
                    Text.span(
                      'Refreshing…',
                      dartStyle:
                          const DartStyle(color: '#94a3b8', fontSize: '13px'),
                    ),
                ],
              ),

              // ── Top 3-stat row ────────────────────────────────────────
              Row(
                dartStyle: const DartStyle(
                  display: Display.grid,
                  gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))',
                  gap: '16px',
                ),
                children: [
                  _statCard(
                    label: 'Total Orders',
                    value: '${orders.length}',
                    icon: '🛍️',
                    accent: '#e0e7ff',
                  ),
                  _statCard(
                    label: 'Lifetime Spend',
                    value: '\$${lifetimeSpend.toStringAsFixed(2)}',
                    icon: '💳',
                    accent: '#dcfce7',
                  ),
                  _statCard(
                    label: 'Member Since',
                    value: '2026',
                    icon: '⭐',
                    accent: '#fef9c3',
                  ),
                ],
              ),

              // ── Two-column: profile + address ─────────────────────────
              Row(
                dartStyle: const DartStyle(
                  display: Display.grid,
                  gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
                  gap: '20px',
                  alignItems: AlignItems.start,
                ),
                children: [
                  // Profile card
                  _card(
                    children: [
                      Row(
                        dartStyle: const DartStyle(
                          gap: '16px',
                          alignItems: AlignItems.center,
                          margin: EdgeInsets.only(bottom: '20px'),
                        ),
                        children: [
                          Container(
                            dartStyle: const DartStyle(
                              width: '52px',
                              height: '52px',
                              radius: '50px',
                              background:
                                  'linear-gradient(135deg, #6366f1, #4f46e5)',
                              display: Display.flex,
                              alignItems: AlignItems.center,
                              justifyContent: JustifyContent.center,
                              color: Colors.white,
                              fontSize: '22px',
                              fontWeight: 700,
                            ),
                            children: [
                              Text.span(
                                userName.isNotEmpty
                                    ? userName[0].toUpperCase()
                                    : '?',
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text.strong(
                                userName,
                                dartStyle: const DartStyle(
                                  fontSize: '17px',
                                  color: '#0f172a',
                                ),
                              ),
                              Text.p(
                                userEmail,
                                dartStyle: const DartStyle(
                                  fontSize: '13px',
                                  color: '#64748b',
                                  margin: EdgeInsets.all(0),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      _divider(),
                      _infoRow(label: 'Full Name', value: userName),
                      _infoRow(label: 'Email Address', value: userEmail),
                      _infoRow(label: 'Account Type', value: 'Customer'),
                    ],
                  ),

                  // Shipping address card
                  _card(
                    children: [
                      Row(
                        dartStyle: const DartStyle(
                          justifyContent: JustifyContent.between,
                          alignItems: AlignItems.center,
                          margin: EdgeInsets.only(bottom: '16px'),
                        ),
                        children: [
                          Text.strong(
                            'Shipping Address',
                            dartStyle: const DartStyle(
                                fontSize: '16px', color: '#0f172a'),
                          ),
                          if (!editingAddress)
                            Button(
                              child: 'Edit',
                              onPressed: (_) {
                                setState(() {
                                  editingAddress = true;
                                  addressForm.data['shippingAddress'] =
                                      shippingAddress;
                                  addressStatus = '';
                                });
                              },
                              variant: ButtonVariant.ghost,
                              tone: Tone.info,
                              dartStyle: const DartStyle(
                                  fontSize: '13px', height: '30px'),
                            ),
                        ],
                      ),
                      if (addressStatus.isNotEmpty)
                        Container(
                          dartStyle: DartStyle(
                            padding: const EdgeInsets.symmetric(
                                horizontal: '12px', vertical: '10px'),
                            radius: '8px',
                            background: addressSuccess ? '#ecfdf5' : '#fef2f2',
                            border: Border.all(
                                color: addressSuccess ? '#a7f3d0' : '#fecaca'),
                            margin: const EdgeInsets.only(bottom: '12px'),
                          ),
                          children: [
                            Text.p(
                              addressStatus,
                              dartStyle: DartStyle(
                                fontSize: '13px',
                                color: addressSuccess ? '#065f46' : '#991b1b',
                                margin: EdgeInsets.all(0),
                              ),
                            ),
                          ],
                        ),
                      if (!editingAddress)
                        Container(
                          dartStyle: const DartStyle(
                            padding: EdgeInsets.all('14px'),
                            radius: '10px',
                            background: '#f1f5f9',
                            border: Border.all(color: '#e2e8f0'),
                          ),
                          children: [
                            Text.p(
                              shippingAddress.isNotEmpty
                                  ? shippingAddress
                                  : 'No shipping address on file.',
                              dartStyle: const DartStyle(
                                fontSize: '14px',
                                color: '#334155',
                                margin: EdgeInsets.all(0),
                                lineHeight: 1.6,
                              ),
                            ),
                          ],
                        ),
                      if (editingAddress)
                        Form(
                          onSubmit: saveAddress,
                          children: [
                            TextField(
                              name: 'shippingAddress',
                              label: 'New Address',
                              controller:
                                  addressForm.controller('shippingAddress'),
                              type: 'text',
                              placeholder: '123 Main St, City, Country',
                              dartStyle: const DartStyle(
                                display: Display.grid,
                                gap: '8px',
                                margin: EdgeInsets.only(bottom: '12px'),
                              ),
                              inputDartStyle: const DartStyle(
                                height: '44px',
                                width: '100%',
                                padding:
                                    EdgeInsets.symmetric(horizontal: '14px'),
                                radius: '10px',
                                border: Border.all(color: '#cbd5e1'),
                                background: '#f8fafc',
                                color: '#0f172a',
                                fontSize: '14px',
                              ),
                            ),
                            Row(
                              dartStyle: const DartStyle(gap: '8px'),
                              children: [
                                Button(
                                  child: 'Save',
                                  variant: ButtonVariant.solid,
                                  props: const {'type': 'submit'},
                                  dartStyle: const DartStyle(
                                    height: '38px',
                                    radius: '8px',
                                    background:
                                        'linear-gradient(135deg, #6366f1, #4f46e5)',
                                    color: Colors.white,
                                    fontSize: '13px',
                                    fontWeight: 700,
                                    border: Border.all(color: 'transparent'),
                                  ),
                                ),
                                Button(
                                  child: 'Cancel',
                                  onPressed: (_) =>
                                      setState(() => editingAddress = false),
                                  variant: ButtonVariant.outline,
                                  tone: Tone.neutral,
                                  dartStyle: const DartStyle(
                                      height: '38px', fontSize: '13px'),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),

              _wishlistPanel(wishlist),

              // ── Order history table ───────────────────────────────────
              _card(
                children: [
                  Row(
                    dartStyle: const DartStyle(
                      display: Display.flex,
                      justifyContent: JustifyContent.between,
                      alignItems: AlignItems.center,
                      margin: EdgeInsets.only(bottom: '18px'),
                    ),
                    children: [
                      Text.h2(
                        'Order History',
                        dartStyle: const DartStyle(
                          fontSize: '18px',
                          fontWeight: 700,
                          color: '#0f172a',
                          margin: EdgeInsets.all(0),
                        ),
                      ),
                      Text.span(
                        '${orders.length} order${orders.length == 1 ? '' : 's'}',
                        dartStyle: const DartStyle(
                          fontSize: '13px',
                          color: '#94a3b8',
                          fontWeight: 600,
                        ),
                      ),
                    ],
                  ),
                  if (orders.isEmpty)
                    Container(
                      dartStyle: const DartStyle(
                        padding: EdgeInsets.symmetric(vertical: '36px'),
                        display: Display.flex,
                        flexDirection: FlexDirection.column,
                        alignItems: AlignItems.center,
                        gap: '10px',
                      ),
                      children: [
                        Text.span(
                          '🛒',
                          dartStyle: const DartStyle(fontSize: '36px'),
                        ),
                        Text.p(
                          'No orders yet.',
                          dartStyle: const DartStyle(
                            color: '#94a3b8',
                            fontSize: '15px',
                            margin: EdgeInsets.all(0),
                          ),
                        ),
                        Link(
                          href: '/store',
                          child: 'Start Shopping →',
                          dartStyle: const DartStyle(
                            color: '#4f46e5',
                            fontSize: '14px',
                            fontWeight: 700,
                          ),
                        ),
                      ],
                    ),
                  if (orders.isNotEmpty)
                    DataTable(
                      columns: const [
                        TableColumn(key: 'number', label: 'Order #'),
                        TableColumn(key: 'date', label: 'Date'),
                        TableColumn(key: 'total', label: 'Total'),
                        TableColumn(key: 'status', label: 'Payment'),
                        TableColumn(key: 'fulfillment', label: 'Fulfillment'),
                      ],
                      rows: [
                        for (final order in orders)
                          TableRowData(
                            key: order['id'],
                            cells: {
                              'number': Button(
                                child: order['number'] ?? '—',
                                onPressed: (_) => setState(() {
                                  selectedOrder = order;
                                }),
                                variant: ButtonVariant.ghost,
                                tone: Tone.info,
                                dartStyle: const DartStyle(
                                  padding: EdgeInsets.all(0),
                                  fontWeight: 700,
                                  fontSize: '14px',
                                  color: '#4f46e5',
                                ),
                              ),
                              'date': order['createdAt']?.isNotEmpty == true
                                  ? order['createdAt']!
                                  : '—',
                              'total': 'USD ${order['total'] ?? '0.00'}',
                              'status': StatusBadge(
                                label: order['paymentStatus'] ??
                                    order['status'] ??
                                    '',
                                tone: _statusTone(
                                    order['paymentStatus'] ?? order['status']),
                              ),
                              'fulfillment': StatusBadge(
                                label: order['fulfillmentStatus'] ?? '',
                                tone: _statusTone(order['fulfillmentStatus']),
                              ),
                            },
                          ),
                      ],
                    ),
                ],
              ),

              // ── Footer links ──────────────────────────────────────────
              Row(
                dartStyle: const DartStyle(
                  display: Display.flex,
                  justifyContent: JustifyContent.center,
                  gap: '24px',
                  padding: EdgeInsets.only(top: '8px', bottom: '24px'),
                ),
                children: [
                  Link(
                    href: '/store',
                    child: 'Shop',
                    dartStyle:
                        const DartStyle(color: '#64748b', fontSize: '13px'),
                  ),
                  Link(
                    href: '/blogs',
                    child: 'Journal',
                    dartStyle:
                        const DartStyle(color: '#64748b', fontSize: '13px'),
                  ),
                  Link(
                    href: '/',
                    child: 'Home',
                    dartStyle:
                        const DartStyle(color: '#64748b', fontSize: '13px'),
                  ),
                ],
              ),
            ],
          ),
          if (selectedOrder != null) _orderDetailModal(selectedOrder!),
        ],
      );
    });
  }

  // ── Helper widgets ─────────────────────────────────────────────────────

  View _statCard({
    required String label,
    required String value,
    required String icon,
    required String accent,
  }) {
    return Container(
      dartStyle: DartStyle(
        padding: const EdgeInsets.all('20px'),
        radius: '16px',
        background: '#ffffff',
        border: const Border.all(color: '#e2e8f0'),
        shadow: '0 1px 3px rgba(0,0,0,0.06)',
        display: Display.flex,
        alignItems: AlignItems.center,
        gap: '14px',
      ),
      style: const {
        'transition': 'transform 0.2s ease, box-shadow 0.2s ease',
        'hover': {
          'transform': 'translateY(-3px)',
          'box-shadow': '0 8px 20px rgba(0,0,0,0.08)'
        },
      },
      children: [
        Container(
          dartStyle: DartStyle(
            width: '44px',
            height: '44px',
            radius: '12px',
            background: accent,
            display: Display.flex,
            alignItems: AlignItems.center,
            justifyContent: JustifyContent.center,
            fontSize: '20px',
          ),
          children: [Text.span(icon)],
        ),
        Column(
          children: [
            Text.strong(
              value,
              dartStyle: const DartStyle(fontSize: '22px', color: '#0f172a'),
            ),
            Text.p(
              label,
              dartStyle: const DartStyle(
                fontSize: '12px',
                color: '#64748b',
                fontWeight: 600,
                margin: EdgeInsets.all(0),
              ),
            ),
          ],
        ),
      ],
    );
  }

  View _card({required List<View> children}) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('24px'),
        radius: '20px',
        background: '#ffffff',
        border: Border.all(color: '#e2e8f0'),
        shadow: '0 1px 3px rgba(0,0,0,0.05)',
      ),
      children: children,
    );
  }

  View _divider() {
    return Container(
      dartStyle: const DartStyle(
        height: '1px',
        background: '#f1f5f9',
        margin: EdgeInsets.symmetric(vertical: '16px'),
      ),
    );
  }

  View _infoRow({required String label, required String value}) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.symmetric(vertical: '10px'),
        display: Display.flex,
        justifyContent: JustifyContent.between,
        alignItems: AlignItems.center,
      ),
      style: const {'border-bottom': '1px solid #f1f5f9'},
      children: [
        Text.span(
          label,
          dartStyle: const DartStyle(
              fontSize: '13px', color: '#64748b', fontWeight: 600),
        ),
        Text.span(
          value.isNotEmpty ? value : '—',
          dartStyle: const DartStyle(
              fontSize: '14px', color: '#0f172a', fontWeight: 500),
        ),
      ],
    );
  }

  Tone _statusTone(String? status) {
    return switch (status) {
      'active' || 'paid' || 'packed' || 'delivered' => Tone.success,
      'pending' || 'draft' || 'unfulfilled' || 'unpaid' => Tone.warning,
      'refunded' || 'returned' || 'cancelled' => Tone.danger,
      _ => Tone.neutral,
    };
  }

  View _orderDetailModal(Map<String, String> order) {
    final itemsList = _parseItems(order['items']);

    return Container(
      dartStyle: const DartStyle(
        position: Position.fixed,
        top: '0',
        left: '0',
        right: '0',
        bottom: '0',
        background: 'rgba(15, 23, 42, 0.6)',
        display: Display.flex,
        alignItems: AlignItems.center,
        justifyContent: JustifyContent.center,
        zIndex: 1000,
        padding: EdgeInsets.all('20px'),
      ),
      children: [
        Container(
          dartStyle: const DartStyle(
            background: '#ffffff',
            radius: '16px',
            width: '100%',
            maxWidth: '650px',
            maxHeight: '90vh',
            overflowY: Overflow.auto,
            shadow:
                '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04)',
            display: Display.flex,
            flexDirection: FlexDirection.column,
          ),
          children: [
            // Modal Header
            Container(
              dartStyle: const DartStyle(
                padding:
                    EdgeInsets.symmetric(horizontal: '24px', vertical: '20px'),
                borderBottom: Border.all(color: '#e2e8f0'),
                display: Display.flex,
                justifyContent: JustifyContent.between,
                alignItems: AlignItems.center,
              ),
              children: [
                Column(
                  children: [
                    Text.strong(
                      'Order Details',
                      dartStyle:
                          const DartStyle(fontSize: '18px', color: '#0f172a'),
                    ),
                    Text.p(
                      '#${order['number']}',
                      dartStyle: const DartStyle(
                          fontSize: '13px',
                          color: '#64748b',
                          margin: EdgeInsets.only(top: '2px')),
                    ),
                  ],
                ),
                Row(
                  dartStyle: const DartStyle(
                      gap: '12px', alignItems: AlignItems.center),
                  children: [
                    Link(
                      href: '/api/orders/${order['id']}/invoice',
                      target: '_blank',
                      child: 'Invoice 📥',
                      variant: ButtonVariant.outline,
                      tone: Tone.info,
                      dartStyle: const DartStyle(
                        height: '34px',
                        padding: EdgeInsets.symmetric(horizontal: '12px'),
                        display: Display.inlineFlex,
                        alignItems: AlignItems.center,
                        textDecoration: TextDecorationStyle.none,
                        fontSize: '13px',
                        radius: '8px',
                      ),
                    ),
                    Button(
                      child: '✕ Close',
                      onPressed: (_) => setState(() {
                        selectedOrder = null;
                      }),
                      variant: ButtonVariant.ghost,
                      tone: Tone.neutral,
                      dartStyle: const DartStyle(height: '34px'),
                    ),
                  ],
                ),
              ],
            ),

            // Modal Body
            Container(
              dartStyle: const DartStyle(
                padding: EdgeInsets.all('24px'),
                display: Display.flex,
                flexDirection: FlexDirection.column,
                gap: '20px',
              ),
              children: [
                _orderTimeline(order),
                Container(
                  dartStyle: const DartStyle(
                    display: Display.grid,
                    gridTemplateColumns: '1fr 1fr',
                    gap: '16px',
                  ),
                  children: [
                    Container(
                      dartStyle: const DartStyle(
                        padding: EdgeInsets.all('16px'),
                        radius: '12px',
                        background: '#f8fafc',
                        border: Border.all(color: '#e2e8f0'),
                      ),
                      children: [
                        Text.strong('Delivery Address',
                            dartStyle: const DartStyle(
                                fontSize: '13px',
                                color: '#475569',
                                display: Display.block,
                                margin: EdgeInsets.only(bottom: '8px'))),
                        Text.p(
                            order['shippingAddress']?.isNotEmpty == true
                                ? order['shippingAddress']!
                                : 'Standard Shipping',
                            dartStyle: const DartStyle(
                                fontSize: '13px',
                                color: '#0f172a',
                                lineHeight: 1.5,
                                margin: EdgeInsets.all(0))),
                      ],
                    ),
                    Container(
                      dartStyle: const DartStyle(
                        padding: EdgeInsets.all('16px'),
                        radius: '12px',
                        background: '#f8fafc',
                        border: Border.all(color: '#e2e8f0'),
                      ),
                      children: [
                        Text.strong('Payment Summary',
                            dartStyle: const DartStyle(
                                fontSize: '13px',
                                color: '#475569',
                                display: Display.block,
                                margin: EdgeInsets.only(bottom: '8px'))),
                        _rowItem('Subtotal',
                            'USD ${(double.parse(order['total'] ?? '0') + double.parse(order['discount'] ?? '0')).toStringAsFixed(2)}'),
                        _rowItem('Discount Applied',
                            '- USD ${double.parse(order['discount'] ?? '0').toStringAsFixed(2)}',
                            isRed: true),
                        _divider(),
                        _rowItem('Total Paid',
                            'USD ${double.parse(order['total'] ?? '0').toStringAsFixed(2)}',
                            isBold: true),
                      ],
                    ),
                  ],
                ),
                Text.strong('Items Ordered',
                    dartStyle:
                        const DartStyle(fontSize: '14px', color: '#0f172a')),
                DataTable(
                  columns: const [
                    TableColumn(key: 'name', label: 'Product'),
                    TableColumn(key: 'price', label: 'Price'),
                    TableColumn(key: 'qty', label: 'Qty'),
                    TableColumn(key: 'subtotal', label: 'Subtotal'),
                  ],
                  rows: [
                    for (final item in itemsList)
                      TableRowData(
                        key: item['name'],
                        cells: {
                          'name': Text.strong(item['name'] ?? '',
                              dartStyle: const DartStyle(fontSize: '13px')),
                          'price': Text.span('USD ${item['price']}'),
                          'qty': Text.span(item['quantity']?.toString() ?? '1'),
                          'subtotal': Text.strong(
                              'USD ${(double.parse(item['price'] ?? '0') * int.parse(item['quantity']?.toString() ?? '1')).toStringAsFixed(2)}',
                              dartStyle: const DartStyle(fontSize: '13px')),
                        },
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

  View _orderTimeline(Map<String, String> order) {
    final status = order['fulfillmentStatus'] ?? 'unfulfilled';
    final isPaid =
        order['paymentStatus'] == 'paid' || order['status'] == 'paid';
    final isShipped = status == 'delivered';

    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '12px',
        background: '#f8fafc',
        border: Border.all(color: '#e2e8f0'),
        display: Display.flex,
        flexDirection: FlexDirection.column,
        gap: '12px',
      ),
      children: [
        Text.strong('Order Timeline',
            dartStyle: const DartStyle(
                fontSize: '13px',
                color: '#475569',
                display: Display.block,
                margin: EdgeInsets.all(0))),
        Timeline(
          items: [
            TimelineItem(
              title: 'Order Placed',
              description: 'We have received your order details.',
              tone: Tone.success,
            ),
            TimelineItem(
              title: 'Payment Processed',
              description: isPaid
                  ? 'Payment verified successfully.'
                  : 'Awaiting invoice payment settlement.',
              tone: isPaid ? Tone.success : Tone.warning,
            ),
            TimelineItem(
              title: 'Shipped & Handed Over',
              description: isShipped
                  ? 'Package delivered to recipient.'
                  : (status == 'packed'
                      ? 'Packed and awaiting carrier pickup.'
                      : 'Under preparation.'),
              tone: isShipped
                  ? Tone.success
                  : (status == 'packed' ? Tone.info : Tone.neutral),
            ),
          ],
        ),
      ],
    );
  }

  List<Map<String, String>> _parseItems(String? rawItems) {
    if (rawItems == null || rawItems.isEmpty) return [];
    try {
      final parsed = jsonDecode(rawItems);
      if (parsed is List) {
        return parsed.map((item) {
          if (item is Map) {
            return {
              'name': item['name']?.toString() ?? 'Item',
              'price': item['price']?.toString() ?? '0.00',
              'quantity': item['quantity']?.toString() ?? '1',
            };
          }
          return <String, String>{};
        }).toList();
      }
    } catch (e) {
      Log.error('Error parsing order items in customer details: $e');
    }
    return [];
  }

  View _rowItem(String label, String val,
      {bool isRed = false, bool isBold = false}) {
    return Row(
      dartStyle: const DartStyle(
        display: Display.flex,
        justifyContent: JustifyContent.between,
        alignItems: AlignItems.center,
        margin: EdgeInsets.only(bottom: '4px'),
      ),
      children: [
        Text.span(label,
            dartStyle: const DartStyle(fontSize: '12px', color: '#64748b')),
        Text.span(
          val,
          dartStyle: DartStyle(
            fontSize: '12px',
            color: isRed ? '#ef4444' : '#0f172a',
            fontWeight: isBold ? 700 : 500,
          ),
        ),
      ],
    );
  }

  View _wishlistPanel(List<Map<String, String>> wishlist) {
    return _card(
      children: [
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
            margin: EdgeInsets.only(bottom: '18px'),
          ),
          children: [
            Text.h2(
              'My Wishlist & Saved Items',
              dartStyle: const DartStyle(
                fontSize: '18px',
                fontWeight: 700,
                color: '#0f172a',
                margin: EdgeInsets.all(0),
              ),
            ),
            Text.span(
              '${wishlist.length} item${wishlist.length == 1 ? '' : 's'}',
              dartStyle: const DartStyle(
                fontSize: '13px',
                color: '#94a3b8',
                fontWeight: 600,
              ),
            ),
          ],
        ),
        if (wishlist.isEmpty)
          Container(
            dartStyle: const DartStyle(
              padding: EdgeInsets.symmetric(vertical: '30px'),
              display: Display.flex,
              flexDirection: FlexDirection.column,
              alignItems: AlignItems.center,
              gap: '10px',
            ),
            children: [
              Text.span(
                '❤️',
                dartStyle: const DartStyle(fontSize: '32px'),
              ),
              Text.p(
                'Your wishlist is empty.',
                dartStyle: const DartStyle(
                  color: '#94a3b8',
                  fontSize: '14px',
                  margin: EdgeInsets.all(0),
                ),
              ),
              Link(
                href: '/store',
                child: 'Browse Products →',
                dartStyle: const DartStyle(
                  color: '#4f46e5',
                  fontSize: '13px',
                  fontWeight: 600,
                  textDecoration: TextDecorationStyle.none,
                ),
              ),
            ],
          )
        else
          Container(
            dartStyle: const DartStyle(
              display: Display.grid,
              gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))',
              gap: '16px',
            ),
            children: [
              for (final p in wishlist) _wishlistItemCard(p),
            ],
          ),
      ],
    );
  }

  View _wishlistItemCard(Map<String, String> p) {
    final name = p['name'] ?? '';
    final slug = p['slug'] ?? '';
    final priceVal = double.tryParse(p['price'] ?? '') ?? 0.0;
    final imageUrl = p['image_url'] ?? '';

    return Container(
      dartStyle: const DartStyle(
        background: '#ffffff',
        radius: '12px',
        border: Border.all(color: '#e2e8f0'),
        overflow: Overflow.hidden,
        display: Display.flex,
        flexDirection: FlexDirection.column,
        padding: EdgeInsets.all('12px'),
      ),
      children: [
        Link(
          href: '/store/products/$slug',
          child: Container(
            dartStyle: const DartStyle(
              height: '140px',
              width: '100%',
              background: '#f8fafc',
              display: Display.flex,
              alignItems: AlignItems.center,
              justifyContent: JustifyContent.center,
              radius: '8px',
              overflow: Overflow.hidden,
              margin: EdgeInsets.only(bottom: '10px'),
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
        Text.strong(
          name,
          dartStyle: const DartStyle(
            fontSize: '14px',
            fontWeight: 700,
            color: '#0f172a',
            margin: EdgeInsets.only(bottom: '4px'),
          ),
        ),
        Text.span(
          '\$${priceVal.toStringAsFixed(2)}',
          dartStyle: const DartStyle(
            fontSize: '13px',
            color: '#6366f1',
            fontWeight: 600,
            margin: EdgeInsets.only(bottom: '12px'),
          ),
        ),
        Container(dartStyle: const DartStyle(flex: 1)),
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
            gap: '8px',
          ),
          children: [
            Link(
              href: '/store/products/$slug',
              child: 'View Item',
              variant: ButtonVariant.solid,
              dartStyle: const DartStyle(
                flex: 1,
                height: '32px',
                fontSize: '12px',
                fontWeight: 700,
                radius: '6px',
                display: Display.inlineFlex,
                alignItems: AlignItems.center,
                justifyContent: JustifyContent.center,
                textDecoration: TextDecorationStyle.none,
              ),
            ),
            Button(
              child: 'Remove',
              onPressed: (_) => toggleWishlist(p['id']?.toString() ?? ''),
              variant: ButtonVariant.outline,
              tone: Tone.danger,
              dartStyle: const DartStyle(
                height: '32px',
                fontSize: '12px',
                fontWeight: 600,
                radius: '6px',
                padding: EdgeInsets.symmetric(horizontal: '10px'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
