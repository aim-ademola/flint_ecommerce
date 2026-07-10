import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';
// Trigger rebuild of framework charts package - v2

class AdminDashboardPage extends StatefulComponent {
  AdminDashboardPage(Map<String, dynamic> props) : _props = props {
    _dashboard = ResourceController<Map<String, dynamic>>(
      initialData: props,
      loader: CommerceApiClient.adminDashboard,
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _dashboard;

  Map<String, dynamic> get props => _props;
  ResourceController<Map<String, dynamic>> get dashboard => _dashboard;
  String get fallbackOperator => props['operator']?.toString() ?? 'Operator';

  @override
  void didMount() {
    dashboard.refresh(silent: true);
  }

  @override
  void willUnmount() {
    dashboard.dispose();
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(dashboard, (snapshot) {
      final data = snapshot.data ?? props;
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
          _sidebar(data),
          _content(data, snapshot.isLoading),
        ],
      );
    });
  }

  View _sidebar(Map<String, dynamic> data) {
    final navigation = _mapList(data['navigation']);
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
            for (final item in navigation)
              _sidebarLink(item['label'] ?? '', item['route'] ?? '#', item['label'] == 'Dashboard'),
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
              border: Border.all(color: 'rgba(255, 255, 255, 0.15)'),
            ),
          ),
        ),
      ],
    );
  }

  View _sidebarLink(String label, String route, bool isActive) {
    return Link(
      href: route,
      child: label,
      dartStyle: DartStyle(
        display: Display.block,
        margin: const EdgeInsets.only(bottom: '6px'),
        padding: const EdgeInsets.symmetric(horizontal: '16px', vertical: '12px'),
        radius: '10px',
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

  View _content(Map<String, dynamic> data, bool loading) {
    final operator = data['operator']?.toString() ?? fallbackOperator;
    final metrics = _mapList(data['metrics']);
    final orders = _mapList(data['orders']);
    final products = _mapList(data['products']);
    final customers = _mapList(data['customers']);
    final workflows = _mapList(data['workflows']);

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
            gap: '18px',
          ),
          children: [
            Column(
              children: [
                Text.p(
                  'Signed in as $operator',
                  dartStyle: const DartStyle(
                    margin: EdgeInsets.all(0),
                    color: '#6b7280',
                    fontWeight: 800,
                  ),
                ),
                Text.h1(
                  'Commerce dashboard',
                  dartStyle: const DartStyle(
                    margin: EdgeInsets.only(top: '6px'),
                    fontSize: '34px',
                    lineHeight: 1.1,
                  ),
                ),
              ],
            ),
            Row(
              dartStyle: const DartStyle(gap: '10px', alignItems: AlignItems.center),
              children: [
                TextField(
                  name: 'search',
                  placeholder: 'Search orders',
                  inputProps: const {'aria-label': 'Search orders'},
                ),
                Button(
                  child: loading ? 'Refreshing' : 'Refresh',
                  loading: loading,
                  onPressed: (_) => dashboard.refresh(silent: true),
                ),
              ],
            ),
          ],
        ),
        Row(
          dartStyle: const DartStyle(
            display: Display.grid,
            gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
            gap: '14px',
          ),
          children: [
            for (final metric in metrics) _metric(metric),
          ],
        ),
        Row(
          dartStyle: const DartStyle(
            display: Display.grid,
            gridTemplateColumns: '1fr 1fr',
            gap: '18px',
            margin: EdgeInsets.only(top: '6px', bottom: '6px'),
          ),
          children: [
            Container(
              dartStyle: const DartStyle(
                padding: EdgeInsets.all('20px'),
                radius: '12px',
                background: '#ffffff',
                border: Border.all(color: '#e5e7eb'),
              ),
              children: [
                Text.strong('Weekly Revenue Trend', dartStyle: const DartStyle(fontSize: '16px', display: Display.block, margin: EdgeInsets.only(bottom: '16px'))),
                LineChart(
                  data: const [1200.0, 1500.0, 1800.0, 1400.0, 2200.0, 2600.0, 3100.0],
                  labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
                  height: 180,
                  strokeColor: '#6366f1',
                  fillColor: 'rgba(99, 102, 241, 0.04)',
                ),
              ],
            ),
            Container(
              dartStyle: const DartStyle(
                padding: EdgeInsets.all('20px'),
                radius: '12px',
                background: '#ffffff',
                border: Border.all(color: '#e5e7eb'),
              ),
              children: [
                Text.strong('Sales by Category', dartStyle: const DartStyle(fontSize: '16px', display: Display.block, margin: EdgeInsets.only(bottom: '16px'))),
                BarChart(
                  data: const [18.0, 12.0, 9.0],
                  labels: const ['Bags', 'Desk', 'Travel'],
                  height: 180,
                  barColor: '#4f46e5',
                ),
              ],
            ),
          ],
        ),
        Row(
          dartStyle: const DartStyle(
            display: Display.grid,
            gridTemplateColumns: 'minmax(0, 1.25fr) minmax(300px, .75fr)',
            gap: '18px',
            alignItems: AlignItems.start,
          ),
          children: [
            _ordersTable(orders),
            _workflowPanel(workflows),
          ],
        ),
        _lowStockAlertsPanel(products),
        _productsTable(products),
        _customersTable(customers),
      ],
    );
  }

  View _lowStockAlertsPanel(List<Map<String, String>> products) {
    final lowStock = products.where((p) {
      final stock = int.tryParse(p['inventory'] ?? '0') ?? 0;
      return stock <= 3;
    }).toList();

    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('20px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
        margin: EdgeInsets.only(top: '18px'),
      ),
      children: [
        Row(
          dartStyle: const DartStyle(
            display: Display.flex,
            justifyContent: JustifyContent.between,
            alignItems: AlignItems.center,
            margin: EdgeInsets.only(bottom: '16px'),
          ),
          children: [
            Row(
              dartStyle: const DartStyle(gap: '8px', alignItems: AlignItems.center),
              children: [
                Text.span('⚠️', dartStyle: const DartStyle(fontSize: '18px')),
                Text.strong(
                  'Inventory Alerts',
                  dartStyle: const DartStyle(fontSize: '16px', color: '#b91c1c'),
                ),
              ],
            ),
            StatusBadge(
              label: '${lowStock.length} items low',
              tone: lowStock.isEmpty ? Tone.success : Tone.danger,
            ),
          ],
        ),
        if (lowStock.isEmpty)
          Container(
            dartStyle: const DartStyle(
              padding: EdgeInsets.all('14px'),
              radius: '8px',
              background: '#f0fdf4',
              border: Border.all(color: '#bbf7d0'),
            ),
            children: [
              Text.p(
                'All products are fully stocked. Keep up the great work! ✓',
                dartStyle: const DartStyle(fontSize: '13px', color: '#15803d', margin: EdgeInsets.all(0)),
              ),
            ],
          )
        else
          DataTable(
            columns: const [
              TableColumn(key: 'product', label: 'Product Name'),
              TableColumn(key: 'sku', label: 'SKU'),
              TableColumn(key: 'category', label: 'Category'),
              TableColumn(key: 'stock', label: 'Stock Level'),
              TableColumn(key: 'status', label: 'Status'),
            ],
            rows: [
              for (final p in lowStock)
                TableRowData(
                  key: p['id'],
                  cells: {
                    'product': Text.strong(p['name'] ?? '', dartStyle: const DartStyle(fontSize: '13px')),
                    'sku': Text.span(p['sku'] ?? '—', dartStyle: const DartStyle(fontSize: '13px', color: '#64748b')),
                    'category': Text.span(p['category'] ?? '—', dartStyle: const DartStyle(fontSize: '13px')),
                    'stock': Text.strong(
                      '${p['inventory']} left',
                      dartStyle: const DartStyle(fontSize: '13px', color: '#ef4444'),
                    ),
                    'status': StatusBadge(
                      label: int.parse(p['inventory'] ?? '0') == 0 ? 'Out of Stock' : 'Low Stock',
                      tone: Tone.danger,
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }

  View _metric(Map<String, String> metric) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '8px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        Text.p(
          metric['label'],
          dartStyle: const DartStyle(
            margin: EdgeInsets.all(0),
            color: '#6b7280',
            fontWeight: 800,
          ),
        ),
        Text.strong(
          metric['value'],
          dartStyle: const DartStyle(
            display: Display.block,
            margin: EdgeInsets.only(top: '10px'),
            fontSize: '28px',
          ),
        ),
        StatusBadge(label: metric['delta'] ?? '', tone: Tone.success),
      ],
    );
  }

  View _ordersTable(List<Map<String, String>> orders) {
    return _panel(
      title: 'Recent orders',
      child: DataTable(
        columns: const [
          TableColumn(key: 'number', label: 'Order'),
          TableColumn(key: 'customerName', label: 'Customer'),
          TableColumn(key: 'total', label: 'Total'),
          TableColumn(key: 'status', label: 'Payment'),
          TableColumn(key: 'fulfillmentStatus', label: 'Fulfillment'),
        ],
        rows: [
          for (final order in orders)
            TableRowData(
              key: order['id'],
              cells: {
                'number': Text.strong(order['number']),
                'customerName': order['customerName'],
                'total': '${order['currency']} ${order['total']}',
                'status': StatusBadge(
                  label: order['status'] ?? '',
                  tone: _statusTone(order['status']),
                ),
                'fulfillmentStatus': order['fulfillmentStatus'],
              },
            ),
        ],
      ),
    );
  }

  View _productsTable(List<Map<String, String>> products) {
    return _panel(
      title: 'Inventory',
      child: DataTable(
        columns: const [
          TableColumn(key: 'name', label: 'Product'),
          TableColumn(key: 'sku', label: 'SKU'),
          TableColumn(key: 'category', label: 'Category'),
          TableColumn(key: 'inventory', label: 'Stock'),
          TableColumn(key: 'status', label: 'Status'),
        ],
        rows: [
          for (final product in products)
            TableRowData(
              key: product['id'],
              cells: {
                'name': Text.strong(product['name']),
                'sku': product['sku'],
                'category': product['category'],
                'inventory': product['inventory'],
                'status': StatusBadge(
                  label: product['status'] ?? '',
                  tone: _statusTone(product['status']),
                ),
              },
            ),
        ],
      ),
    );
  }

  View _customersTable(List<Map<String, String>> customers) {
    return _panel(
      title: 'Customers (${customers.length})',
      child: customers.isEmpty
          ? Text.p(
              'No customers yet.',
              dartStyle: const DartStyle(color: '#6b7280', margin: EdgeInsets.all(0)),
            )
          : DataTable(
              columns: const [
                TableColumn(key: 'name', label: 'Name'),
                TableColumn(key: 'email', label: 'Email'),
                TableColumn(key: 'shippingAddress', label: 'Shipping Address'),
              ],
              rows: [
                for (final customer in customers)
                  TableRowData(
                    key: customer['id'],
                    cells: {
                      'name': Text.strong(customer['name'] ?? '—'),
                      'email': customer['email'] ?? '—',
                      'shippingAddress': customer['shippingAddress']?.isNotEmpty == true
                          ? customer['shippingAddress']!
                          : '—',
                    },
                  ),
              ],
            ),
    );
  }

  View _workflowPanel(List<Map<String, String>> workflows) {
    return _panel(
      title: 'Reusable workflows',
      child: Column(
        children: [
          for (final workflow in workflows)
            Container(
              dartStyle: const DartStyle(
                padding: EdgeInsets.symmetric(horizontal: '0', vertical: '12px'),
              ),
              style: const {'border-bottom': '1px solid #eef2f7'},
              children: [
                Row(
                  dartStyle: const DartStyle(
                    display: Display.flex,
                    justifyContent: JustifyContent.between,
                    gap: '12px',
                  ),
                  children: [
                    Text.strong(workflow['title']),
                    StatusBadge(label: workflow['state'] ?? '', tone: Tone.info),
                  ],
                ),
                Text.p(
                  workflow['description'],
                  dartStyle: const DartStyle(
                    margin: EdgeInsets.only(top: '6px', bottom: '0'),
                    color: '#6b7280',
                    lineHeight: 1.55,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  View _panel({required String title, required View child}) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '8px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        Text.h2(
          title,
          dartStyle: const DartStyle(
            margin: EdgeInsets.only(bottom: '14px'),
            fontSize: '18px',
          ),
        ),
        child,
      ],
    );
  }

  Tone _statusTone(String? status) {
    return switch (status) {
      'active' || 'paid' || 'packed' => Tone.success,
      'pending' || 'draft' || 'unfulfilled' => Tone.warning,
      'refunded' || 'returned' => Tone.danger,
      _ => Tone.neutral,
    };
  }

  List<Map<String, String>> _mapList(Object? raw) {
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
