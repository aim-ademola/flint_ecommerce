import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';

class AdminUsersPage extends StatefulComponent {
  AdminUsersPage(this._props) {
    _users = ResourceController<Map<String, dynamic>>(
      initialData: {'users': _props['users'] ?? []},
      loader: () async {
        final res = await CommerceApiClient.adminUsers();
        return {'users': res['users'] ?? []};
      },
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _users;

  String? deletingId;
  String statusMessage = '';
  bool statusSuccess = false;

  @override
  void didMount() {
    _users.refresh(silent: true);
  }

  @override
  void willUnmount() {
    _users.dispose();
  }

  Future<void> handleDelete(String id) async {
    try {
      await CommerceApiClient.deleteUser(id);
      setState(() {
        statusMessage = 'User deleted successfully.';
        statusSuccess = true;
        deletingId = null;
      });
      _users.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to delete user: ${e.toString()}';
        statusSuccess = false;
        deletingId = null;
      });
    }
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_users, (snapshot) {
      final list = _mapList(snapshot.data?['users'] ?? _props['users']);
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
              border: Border.all(color: 'rgba(255, 255, 255, 0.15)'),
            ),
          ),
        ),
      ],
    );
  }

  View _sidebarLink(String label, String route) {
    final isActive = label == 'Users';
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

  View _content(List<Map<String, String>> usersList, bool loading) {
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
                  'Registered Users',
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '6px'), fontSize: '34px', lineHeight: 1.1),
                ),
              ],
            ),
            if (loading)
              Text.span(
                'Refreshing...',
                dartStyle: const DartStyle(color: '#94a3b8', fontSize: '13px'),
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

        _usersTablePanel(usersList),
      ],
    );
  }

  View _usersTablePanel(List<Map<String, String>> usersList) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        if (usersList.isEmpty)
          Text.p('No users registered.', dartStyle: const DartStyle(color: '#6b7280'))
        else
          DataTable(
            columns: const [
              TableColumn(key: 'avatar', label: 'Avatar'),
              TableColumn(key: 'name', label: 'Name'),
              TableColumn(key: 'email', label: 'Email'),
              TableColumn(key: 'role', label: 'Role'),
              TableColumn(key: 'address', label: 'Shipping Address'),
              TableColumn(key: 'actions', label: 'Actions'),
            ],
            rows: [
              for (final u in usersList)
                TableRowData(
                  key: u['id'],
                  cells: {
                    'avatar': Container(
                      dartStyle: const DartStyle(
                        width: '36px',
                        height: '36px',
                        radius: '50px',
                        background: '#e0e7ff',
                        display: Display.flex,
                        alignItems: AlignItems.center,
                        justifyContent: JustifyContent.center,
                        color: '#4f46e5',
                        fontWeight: 700,
                      ),
                      children: [
                        Text.span(u['name']?.isNotEmpty == true ? u['name']![0].toUpperCase() : '?'),
                      ],
                    ),
                    'name': Text.strong(u['name'] ?? '—'),
                    'email': u['email'] ?? '—',
                    'role': StatusBadge(
                      label: u['role'] ?? 'customer',
                      tone: u['role'] == 'operator' ? Tone.info : Tone.success,
                    ),
                    'address': u['shipping_address']?.isNotEmpty == true ? u['shipping_address']! : '—',
                    'actions': Row(
                      dartStyle: const DartStyle(gap: '8px'),
                      children: [
                        if (deletingId == u['id']) ...[
                          Button(
                            child: 'Confirm',
                            onPressed: (_) => handleDelete(u['id'] ?? ''),
                            variant: ButtonVariant.solid,
                            tone: Tone.danger,
                            dartStyle: const DartStyle(fontSize: '13px', padding: EdgeInsets.all('4px')),
                          ),
                          Button(
                            child: 'Cancel',
                            onPressed: (_) => setState(() => deletingId = null),
                            variant: ButtonVariant.ghost,
                            tone: Tone.neutral,
                            dartStyle: const DartStyle(fontSize: '13px', padding: EdgeInsets.all('4px')),
                          ),
                        ] else ...[
                          Button(
                            child: 'Delete',
                            onPressed: (_) => setState(() => deletingId = u['id']),
                            variant: ButtonVariant.ghost,
                            tone: Tone.danger,
                            dartStyle: const DartStyle(fontSize: '13px', padding: EdgeInsets.all('4px')),
                          ),
                        ],
                      ],
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }

  List<Map<String, String>> _mapList(Object? raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((item) {
        return {
          for (final entry in item.entries) entry.key.toString(): entry.value?.toString() ?? '',
        };
      }).toList();
    }
    return const [];
  }
}
