import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';

class AdminCouponsPage extends StatefulComponent {
  AdminCouponsPage(this._props) {
    _coupons = ResourceController<Map<String, dynamic>>(
      initialData: const {'coupons': []},
      loader: () async {
        final res = await CommerceApiClient.adminCoupons();
        return {'coupons': res['data'] ?? []};
      },
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _coupons;

  bool isAdding = false;
  String? deletingId;

  final FormController couponForm = useForm({
    'code': '',
    'type': 'percentage',
    'value': '',
  });

  String statusMessage = '';
  bool statusSuccess = false;

  @override
  void didMount() {
    _coupons.refresh(silent: true);
  }

  @override
  void willUnmount() {
    _coupons.dispose();
  }

  void startAdd() {
    setState(() {
      isAdding = true;
      deletingId = null;
      couponForm.clearErrors();
      couponForm.data.addAll({
        'code': '',
        'type': 'percentage',
        'value': '',
      });
      statusMessage = '';
    });
  }

  Future<void> handleSave(Object event) async {
    FlintEvent.preventDefault(event);
    setState(() {
      statusMessage = '';
      couponForm.processing = true;
    });

    try {
      final code = couponForm.data['code']?.toString().trim().toUpperCase() ?? '';
      final type = couponForm.data['type']?.toString().trim() ?? 'percentage';
      final valStr = couponForm.data['value']?.toString().trim() ?? '0';
      final value = double.tryParse(valStr) ?? 0.0;

      if (code.isEmpty) {
        throw 'Coupon code is required.';
      }
      if (value <= 0) {
        throw 'Coupon value must be greater than 0.';
      }

      await CommerceApiClient.createCoupon({
        'code': code,
        'type': type,
        'value': value,
      });

      setState(() {
        isAdding = false;
        statusMessage = 'Coupon created successfully.';
        statusSuccess = true;
      });
      _coupons.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to save coupon: ${e.toString()}';
        statusSuccess = false;
      });
    } finally {
      setState(() {
        couponForm.processing = false;
      });
    }
  }

  Future<void> handleDelete(String id) async {
    try {
      await CommerceApiClient.deleteCoupon(id);
      setState(() {
        statusMessage = 'Coupon deleted successfully.';
        statusSuccess = true;
        deletingId = null;
      });
      _coupons.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to delete coupon: ${e.toString()}';
        statusSuccess = false;
        deletingId = null;
      });
    }
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_coupons, (snapshot) {
      final rawList = snapshot.data?['coupons'];
      final list = rawList is List
          ? rawList.whereType<Map>().map((c) {
              return {for (final e in c.entries) e.key.toString(): e.value?.toString() ?? ''};
            }).toList()
          : <Map<String, String>>[];

      return Container(
        props: const {'role': 'main'},
        dartStyle: const DartStyle(
          minHeight: '100vh',
          display: Display.grid,
          gridTemplateColumns: '280px minmax(0, 1fr)',
          background: '#f6f7f9',
          color: '#111827',
        ),
        children: [
          _sidebar(),
          _content(list, snapshot.isLoading),
        ],
      );
    });
  }

  View _sidebar() {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('24px'),
        background: 'linear-gradient(180deg, #1e1b4b, #0f172a)',
        borderRight: Border.all(color: 'rgba(255, 255, 255, 0.08)'),
        color: Colors.white,
        display: Display.flex,
        flexDirection: FlexDirection.column,
        gap: '28px',
      ),
      children: [
        Row(
          dartStyle: const DartStyle(gap: '12px', alignItems: AlignItems.center),
          children: [
            Container(
              dartStyle: const DartStyle(
                width: '32px',
                height: '32px',
                radius: '10px',
                background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                shadow: '0 4px 12px rgba(99, 102, 241, 0.3)',
              ),
            ),
            Text.strong('Aura Luxe', dartStyle: const DartStyle(color: Colors.white, fontSize: '16px', letterSpacing: '-0.02em')),
          ],
        ),
        Column(
          children: [
            _sidebarLink('Dashboard', '/admin'),
            _sidebarLink('Products', '/admin/products'),
            _sidebarLink('Categories', '/admin/categories'),
            _sidebarLink('Blogs', '/admin/blogs'),
            _sidebarLink('Orders', '/admin/orders'),
            _sidebarLink('Users', '/admin/users'),
            _sidebarLink('Coupons', '/admin/coupons'),
            _sidebarLink('Inbox', '/admin/chat'),
          ],
        ),
        Container(dartStyle: const DartStyle(flex: 1)),
        Link(
          href: '/store',
          child: 'Storefront ↗',
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.center,
            alignItems: AlignItems.center,
            height: '42px',
            radius: '10px',
            background: 'rgba(255, 255, 255, 0.03)',
            border: Border.all(color: 'rgba(255, 255, 255, 0.08)'),
            color: '#94a3b8',
            fontSize: '13px',
            fontWeight: 600,
            textDecoration: TextDecorationStyle.none,
            transition: 'all 0.2s ease',
            hover: DartStyle(
              background: 'rgba(255, 255, 255, 0.08)',
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  View _sidebarLink(String label, String route) {
    final isActive = route == '/admin/coupons';
    return Link(
      href: route,
      child: label,
      dartStyle: DartStyle(
        display: Display.flex,
        alignItems: AlignItems.center,
        height: '44px',
        padding: const EdgeInsets.symmetric(horizontal: '16px'),
        radius: '8px',
        margin: const EdgeInsets.only(bottom: '4px'),
        background: isActive ? 'linear-gradient(90deg, rgba(99, 102, 241, 0.12), rgba(99, 102, 241, 0.02))' : 'transparent',
        color: isActive ? '#a5b4fc' : '#94a3b8',
        fontWeight: isActive ? 700 : 500,
        fontSize: '14px',
        textDecoration: TextDecorationStyle.none,
        borderLeft: isActive ? const Border(width: 3, color: '#6366f1') : const Border(width: 0, color: Colors.transparent),
        transition: 'all 0.2s ease',
        hover: DartStyle(
          background: 'rgba(255, 255, 255, 0.04)',
          color: Colors.white,
        ),
      ),
    );
  }

  View _content(List<Map<String, String>> list, bool loading) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('28px'),
        display: Display.grid,
        gap: '22px',
      ),
      children: [
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
          ),
          children: [
            Column(
              children: [
                Text.p(
                  'Operator Workspace',
                  dartStyle: const DartStyle(margin: EdgeInsets.all(0), color: '#6b7280', fontWeight: 800),
                ),
                Text.h1(
                  'Promo Coupons',
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '6px'), fontSize: '34px', lineHeight: 1.1),
                ),
              ],
            ),
            if (!isAdding)
              Button(
                child: '+ Create Coupon',
                onPressed: (_) => startAdd(),
                variant: ButtonVariant.solid,
                dartStyle: const DartStyle(
                  background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                  color: Colors.white,
                  radius: '10px',
                  fontWeight: 700,
                  border: Border.all(color: 'transparent'),
                ),
              ),
          ],
        ),

        if (statusMessage.isNotEmpty)
          Container(
            dartStyle: DartStyle(
              padding: const EdgeInsets.symmetric(horizontal: '16px', vertical: '12px'),
              radius: '12px',
              background: statusSuccess ? '#ecfdf5' : '#fef2f2',
              border: Border.all(color: statusSuccess ? '#a7f3d0' : '#fecaca'),
            ),
            children: [
              Text.p(
                statusMessage,
                dartStyle: DartStyle(
                  fontSize: '14px',
                  color: statusSuccess ? '#065f46' : '#991b1b',
                  margin: EdgeInsets.all(0),
                ),
              ),
            ],
          ),

        if (isAdding) _couponFormPanel() else _couponsTablePanel(list),
      ],
    );
  }

  View _couponFormPanel() {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('24px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        Text.h2('Create New Coupon', dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '20px'), fontSize: '20px')),
        Form(
          onSubmit: handleSave,
          children: [
            TextField(
              name: 'code',
              label: 'Coupon Code',
              controller: couponForm.controller('code'),
              placeholder: 'e.g. SUMMER30',
              inputDartStyle: _inputStyle,
              dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '16px')),
            ),
            Container(
              dartStyle: const DartStyle(
                display: Display.grid,
                gap: '8px',
                margin: EdgeInsets.only(bottom: '16px'),
              ),
              children: [
                Text.strong(
                  'Discount Type',
                  dartStyle: const DartStyle(fontSize: '13px', color: '#4b5563', fontWeight: 600),
                ),
                Select(
                  name: 'type',
                  value: couponForm.data['type'] ?? 'percentage',
                  onChanged: (event) {
                    setState(() {
                      couponForm.data['type'] = FlintEvent.value(event);
                    });
                  },
                  options: const [
                    SelectOption(value: 'percentage', label: 'Percentage (%)'),
                    SelectOption(value: 'fixed', label: 'Fixed Amount (USD)'),
                  ],
                  dartStyle: _inputStyle,
                ),
              ],
            ),
            TextField(
              name: 'value',
              label: 'Discount Value',
              controller: couponForm.controller('value'),
              placeholder: 'e.g. 20',
              inputDartStyle: _inputStyle,
              dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '24px')),
            ),
            Row(
              dartStyle: const DartStyle(gap: '12px'),
              children: [
                Button(
                  child: couponForm.processing ? 'Saving...' : 'Save Coupon',
                  loading: couponForm.processing,
                  variant: ButtonVariant.solid,
                  props: const {'type': 'submit'},
                  dartStyle: const DartStyle(
                    background: 'linear-gradient(135deg, #6366f1, #4f46e5)',
                    color: Colors.white,
                    radius: '8px',
                    fontWeight: 700,
                    border: Border.all(color: 'transparent'),
                    padding: EdgeInsets.symmetric(horizontal: '20px', vertical: '10px'),
                  ),
                ),
                Button(
                  child: 'Cancel',
                  onPressed: (_) => setState(() => isAdding = false),
                  variant: ButtonVariant.outline,
                  tone: Tone.neutral,
                  dartStyle: const DartStyle(
                    radius: '8px',
                    fontWeight: 600,
                    padding: EdgeInsets.symmetric(horizontal: '20px', vertical: '10px'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  View _couponsTablePanel(List<Map<String, String>> list) {
    if (list.isEmpty) {
      return Container(
        dartStyle: const DartStyle(
          padding: EdgeInsets.symmetric(vertical: '60px'),
          background: '#ffffff',
          radius: '12px',
          border: Border.all(color: '#e5e7eb'),
          display: Display.flex,
          flexDirection: FlexDirection.column,
          alignItems: AlignItems.center,
          gap: '12px',
        ),
        children: [
          Text.span('🎟️', dartStyle: const DartStyle(fontSize: '40px')),
          Text.p('No coupons registered yet.', dartStyle: const DartStyle(color: '#6b7280', fontSize: '15px', margin: EdgeInsets.all(0))),
          Button(
            child: 'Create your first coupon',
            onPressed: (_) => startAdd(),
            variant: ButtonVariant.outline,
            tone: Tone.info,
          ),
        ],
      );
    }

    return Container(
      dartStyle: const DartStyle(
        background: '#ffffff',
        radius: '12px',
        border: Border.all(color: '#e5e7eb'),
        overflow: Overflow.hidden,
      ),
      children: [
        DataTable(
          columns: const [
            TableColumn(key: 'code', label: 'Coupon Code'),
            TableColumn(key: 'type', label: 'Type'),
            TableColumn(key: 'value', label: 'Discount Value'),
            TableColumn(key: 'status', label: 'Status'),
            TableColumn(key: 'actions', label: 'Actions'),
          ],
          rows: [
            for (final coupon in list)
              TableRowData(
                key: coupon['id'],
                cells: {
                  'code': Text.strong(coupon['code'] ?? '', dartStyle: const DartStyle(color: '#4f46e5')),
                  'type': Text.span((coupon['type'] ?? 'percentage').toUpperCase()),
                  'value': Text.span(coupon['type'] == 'fixed' ? '\$${coupon['value']}' : '${coupon['value']}%'),
                  'status': StatusBadge(
                    label: coupon['active'] == '1' ? 'Active' : 'Inactive',
                    tone: coupon['active'] == '1' ? Tone.success : Tone.neutral,
                  ),
                  'actions': Row(
                    dartStyle: const DartStyle(gap: '8px'),
                    children: [
                      if (deletingId == coupon['id'])
                        Row(
                          dartStyle: const DartStyle(gap: '4px'),
                          children: [
                            Button(
                              child: 'Confirm',
                              onPressed: (_) => handleDelete(coupon['id']!),
                              variant: ButtonVariant.solid,
                              tone: Tone.danger,
                              dartStyle: const DartStyle(fontSize: '11px', height: '26px'),
                            ),
                            Button(
                              child: 'Cancel',
                              onPressed: (_) => setState(() => deletingId = null),
                              variant: ButtonVariant.ghost,
                              tone: Tone.neutral,
                              dartStyle: const DartStyle(fontSize: '11px', height: '26px'),
                            ),
                          ],
                        )
                      else
                        Button(
                          child: 'Delete',
                          onPressed: (_) => setState(() => deletingId = coupon['id']),
                          variant: ButtonVariant.outline,
                          tone: Tone.danger,
                          dartStyle: const DartStyle(fontSize: '12px', height: '28px'),
                        ),
                    ],
                  ),
                },
              ),
          ],
        ),
      ],
    );
  }

  static const _inputStyle = DartStyle(
    height: '44px',
    width: '100%',
    padding: EdgeInsets.symmetric(horizontal: '14px'),
    radius: '8px',
    border: Border.all(color: '#cbd5e1'),
    background: '#f8fafc',
    color: '#0f172a',
    fontSize: '14px',
  );
}
