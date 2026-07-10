import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';

class AdminCategoriesPage extends StatefulComponent {
  AdminCategoriesPage(this._props) {
    _categories = ResourceController<Map<String, dynamic>>(
      initialData: {'categories': _props['categories'] ?? []},
      loader: () async {
        final res = await CommerceApiClient.adminCategories();
        return {'categories': res['data'] ?? []};
      },
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _categories;

  bool isAdding = false;
  String? editingId;
  String? deletingId;

  final FormController categoryForm = useForm({
    'name': '',
    'imageUrl': '',
  });

  String statusMessage = '';
  bool statusSuccess = false;

  @override
  void didMount() {
    _categories.refresh(silent: true);
  }

  @override
  void willUnmount() {
    _categories.dispose();
  }

  void startAdd() {
    setState(() {
      isAdding = true;
      editingId = null;
      deletingId = null;
      categoryForm.clearErrors();
      categoryForm.data.addAll({
        'name': '',
        'imageUrl': '',
      });
      statusMessage = '';
    });
  }

  void startEdit(Map<String, dynamic> cat) {
    setState(() {
      isAdding = false;
      editingId = cat['id']?.toString();
      deletingId = null;
      categoryForm.clearErrors();
      categoryForm.data.addAll({
        'name': cat['name']?.toString() ?? '',
        'imageUrl': cat['image_url']?.toString() ?? '',
      });
      statusMessage = '';
    });
  }

  Future<void> handleSave(Object event) async {
    FlintEvent.preventDefault(event);
    setState(() {
      statusMessage = '';
      categoryForm.processing = true;
    });

    try {
      if (editingId != null) {
        await CommerceApiClient.updateCategory(editingId!, categoryForm.data);
        setState(() {
          editingId = null;
          statusMessage = 'Category updated successfully.';
          statusSuccess = true;
        });
      } else {
        await CommerceApiClient.createCategory(categoryForm.data);
        setState(() {
          isAdding = false;
          statusMessage = 'Category created successfully.';
          statusSuccess = true;
        });
      }
      _categories.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to save category: ${e.toString()}';
        statusSuccess = false;
      });
    } finally {
      setState(() {
        categoryForm.processing = false;
      });
    }
  }

  Future<void> handleDelete(String id) async {
    try {
      await CommerceApiClient.deleteCategory(id);
      setState(() {
        statusMessage = 'Category deleted successfully.';
        statusSuccess = true;
        deletingId = null;
      });
      _categories.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to delete category: ${e.toString()}';
        statusSuccess = false;
        deletingId = null;
      });
    }
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_categories, (snapshot) {
      final list = _mapList(snapshot.data?['categories'] ?? _props['categories']);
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
    final isActive = label == 'Categories';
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

  View _content(List<Map<String, String>> list, bool loading) {
    final showForm = isAdding || editingId != null;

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
                  'Categories Catalog',
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '6px'), fontSize: '34px', lineHeight: 1.1),
                ),
              ],
            ),
            if (!showForm)
              Button(
                child: '+ Add Category',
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

        if (showForm) _categoryFormPanel() else _categoriesTablePanel(list),
      ],
    );
  }

  View _categoryFormPanel() {
    final title = editingId != null ? 'Edit Category' : 'Add New Category';

    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('24px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        Text.h2(title, dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '20px'), fontSize: '20px')),
        Form(
          onSubmit: handleSave,
          children: [
            TextField(
              name: 'name',
              label: 'Category Name',
              controller: categoryForm.controller('name'),
              placeholder: 'e.g. Living Room',
              inputDartStyle: _inputStyle,
              dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '16px')),
            ),
            TextField(
              name: 'imageUrl',
              label: 'Image URL / Cover Path',
              controller: categoryForm.controller('imageUrl'),
              placeholder: '/assets/images/category_new.png',
              inputDartStyle: _inputStyle,
              dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '24px')),
            ),
            Row(
              dartStyle: const DartStyle(gap: '12px'),
              children: [
                Button(
                  child: categoryForm.processing ? 'Saving...' : 'Save Category',
                  loading: categoryForm.processing,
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
                  onPressed: (_) => setState(() {
                    isAdding = false;
                    editingId = null;
                  }),
                  variant: ButtonVariant.outline,
                  tone: Tone.neutral,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  View _categoriesTablePanel(List<Map<String, String>> list) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        if (list.isEmpty)
          Text.p('No categories found. Click "+ Add Category" to create one.', dartStyle: const DartStyle(color: '#6b7280'))
        else
          DataTable(
            columns: const [
              TableColumn(key: 'image', label: 'Cover'),
              TableColumn(key: 'name', label: 'Name'),
              TableColumn(key: 'slug', label: 'Slug'),
              TableColumn(key: 'actions', label: 'Actions'),
            ],
            rows: [
              for (final cat in list)
                TableRowData(
                  key: cat['id'],
                  cells: {
                    'image': Container(
                      dartStyle: const DartStyle(
                        width: '40px',
                        height: '40px',
                        radius: '6px',
                        background: '#f1f5f9',
                        display: Display.flex,
                        alignItems: AlignItems.center,
                        justifyContent: JustifyContent.center,
                      ),
                      children: [
                        if (cat['image_url']?.isNotEmpty == true)
                          Image(src: cat['image_url']!, dartStyle: const DartStyle(width: '100%', height: '100%', objectFit: ObjectFit.cover))
                        else
                          Text.span('📁', dartStyle: const DartStyle(fontSize: '18px')),
                      ],
                    ),
                    'name': Text.strong(cat['name'] ?? ''),
                    'slug': cat['slug'] ?? '',
                    'actions': Row(
                      dartStyle: const DartStyle(gap: '8px'),
                      children: [
                        if (deletingId == cat['id']) ...[
                          Button(
                            child: 'Confirm',
                            onPressed: (_) => handleDelete(cat['id'] ?? ''),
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
                            child: 'Edit',
                            onPressed: (_) => startEdit(cat),
                            variant: ButtonVariant.ghost,
                            tone: Tone.info,
                            dartStyle: const DartStyle(fontSize: '13px', padding: EdgeInsets.all('4px')),
                          ),
                          Button(
                            child: 'Delete',
                            onPressed: (_) => setState(() => deletingId = cat['id']),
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

  DartStyle get _inputStyle => const DartStyle(
        height: '44px',
        width: '100%',
        padding: EdgeInsets.symmetric(horizontal: '12px'),
        radius: '8px',
        border: Border.all(color: '#cbd5e1'),
        background: '#f8fafc',
        color: '#0f172a',
        fontSize: '14px',
      );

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
