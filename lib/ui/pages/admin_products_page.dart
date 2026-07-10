import 'package:flint_dart/flint_ui.dart';
import 'package:flint_commerce_starter/ui/services/commerce_api_client.dart';

class AdminProductsPage extends StatefulComponent {
  AdminProductsPage(this._props) {
    _products = ResourceController<Map<String, dynamic>>(
      initialData: {'products': _props['products'] ?? []},
      loader: () async {
        final res = await CommerceApiClient.adminProducts();
        return {'products': res['data'] ?? []};
      },
    );
  }

  final Map<String, dynamic> _props;
  late final ResourceController<Map<String, dynamic>> _products;

  bool isAdding = false;
  String? editingId;
  String? deletingId;

  // Form states
  final FormController productForm = useForm({
    'name': '',
    'sku': '',
    'price': '0.00',
    'inventory': '0',
    'category': '',
    'description': '',
    'imageUrl': '',
    'status': 'active',
  });

  String statusMessage = '';
  bool statusSuccess = false;

  @override
  void didMount() {
    _products.refresh(silent: true);
  }

  @override
  void willUnmount() {
    _products.dispose();
  }

  void startAdd() {
    setState(() {
      isAdding = true;
      editingId = null;
      deletingId = null;
      productForm.clearErrors();
      productForm.data.addAll({
        'name': '',
        'sku': '',
        'price': '0.00',
        'inventory': '0',
        'category': _props['categories']?.isNotEmpty == true ? _props['categories'][0]['name'] : '',
        'description': '',
        'imageUrl': '',
        'status': 'active',
      });
      statusMessage = '';
    });
  }

  void startEdit(Map<String, dynamic> prod) {
    setState(() {
      isAdding = false;
      editingId = prod['id']?.toString();
      deletingId = null;
      productForm.clearErrors();
      productForm.data.addAll({
        'name': prod['name']?.toString() ?? '',
        'sku': prod['sku']?.toString() ?? '',
        'price': prod['price']?.toString() ?? '0.00',
        'inventory': prod['inventory']?.toString() ?? '0',
        'category': prod['category']?.toString() ?? '',
        'description': prod['description']?.toString() ?? '',
        'imageUrl': prod['image_url']?.toString() ?? '',
        'status': prod['status']?.toString() ?? 'active',
      });
      statusMessage = '';
    });
  }

  Future<void> handleSave(Object event) async {
    FlintEvent.preventDefault(event);
    setState(() {
      statusMessage = '';
      productForm.processing = true;
    });

    try {
      if (editingId != null) {
        await CommerceApiClient.updateProduct(editingId!, productForm.data);
        setState(() {
          editingId = null;
          statusMessage = 'Product updated successfully.';
          statusSuccess = true;
        });
      } else {
        await CommerceApiClient.createProduct(productForm.data);
        setState(() {
          isAdding = false;
          statusMessage = 'Product created successfully.';
          statusSuccess = true;
        });
      }
      _products.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to save product: ${e.toString()}';
        statusSuccess = false;
      });
    } finally {
      setState(() {
        productForm.processing = false;
      });
    }
  }

  Future<void> handleDelete(String id) async {
    try {
      await CommerceApiClient.deleteProduct(id);
      setState(() {
        statusMessage = 'Product deleted successfully.';
        statusSuccess = true;
        deletingId = null;
      });
      _products.refresh(silent: true);
    } catch (e) {
      setState(() {
        statusMessage = 'Failed to delete product: ${e.toString()}';
        statusSuccess = false;
        deletingId = null;
      });
    }
  }

  @override
  View build() {
    return ResourceView<Map<String, dynamic>>(_products, (snapshot) {
      final list = _mapList(snapshot.data?['products'] ?? _props['products']);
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
    final isActive = label == 'Products';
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

  View _content(List<Map<String, String>> productsList, bool loading) {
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
                  'Products Catalog',
                  dartStyle: const DartStyle(margin: EdgeInsets.only(top: '6px'), fontSize: '34px', lineHeight: 1.1),
                ),
              ],
            ),
            if (!showForm)
              Button(
                child: '+ Add Product',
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

        if (showForm) _productFormPanel() else _productsTablePanel(productsList),
      ],
    );
  }

  View _productFormPanel() {
    final title = editingId != null ? 'Edit Product' : 'Add New Product';
    final categories = _mapList(_props['categories']);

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
            Row(
              dartStyle: const DartStyle(display: Display.grid, gridTemplateColumns: '1fr 1fr', gap: '16px', margin: EdgeInsets.only(bottom: '16px')),
              children: [
                TextField(
                  name: 'name',
                  label: 'Product Name',
                  controller: productForm.controller('name'),
                  placeholder: 'e.g. Leather Satchel',
                  inputDartStyle: _inputStyle,
                ),
                TextField(
                  name: 'sku',
                  label: 'SKU Code',
                  controller: productForm.controller('sku'),
                  placeholder: 'e.g. FC-BAG-089',
                  inputDartStyle: _inputStyle,
                ),
              ],
            ),
            Row(
              dartStyle: const DartStyle(display: Display.grid, gridTemplateColumns: '1fr 1fr 1fr', gap: '16px', margin: EdgeInsets.only(bottom: '16px')),
              children: [
                TextField(
                  name: 'price',
                  label: 'Price (USD)',
                  controller: productForm.controller('price'),
                  placeholder: '89.00',
                  inputDartStyle: _inputStyle,
                ),
                TextField(
                  name: 'inventory',
                  label: 'Stock Quantity',
                  controller: productForm.controller('inventory'),
                  placeholder: '15',
                  inputDartStyle: _inputStyle,
                ),
                Column(
                  dartStyle: const DartStyle(display: Display.grid, gap: '8px'),
                  children: [
                    Text.span('Category', dartStyle: const DartStyle(fontSize: '14px', fontWeight: 600)),
                    Select(
                      name: 'category',
                      value: productForm.data['category'] ?? '',
                      onChanged: (event) {
                        setState(() {
                          productForm.data['category'] = FlintEvent.value(event);
                        });
                      },
                      options: [
                        for (final cat in categories)
                          SelectOption(value: cat['name'] ?? '', label: cat['name'] ?? ''),
                      ],
                      dartStyle: _inputStyle,
                    ),
                  ],
                ),
              ],
            ),
            TextField(
              name: 'imageUrl',
              label: 'Image URL',
              controller: productForm.controller('imageUrl'),
              placeholder: '/assets/images/product.png',
              inputDartStyle: _inputStyle,
              dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '16px')),
            ),
            TextField(
              name: 'description',
              label: 'Product Description',
              controller: productForm.controller('description'),
              placeholder: 'Write a premium description...',
              inputDartStyle: _inputStyle,
              dartStyle: const DartStyle(margin: EdgeInsets.only(bottom: '24px')),
            ),
            Row(
              dartStyle: const DartStyle(gap: '12px'),
              children: [
                Button(
                  child: productForm.processing ? 'Saving...' : 'Save Product',
                  loading: productForm.processing,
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

  View _productsTablePanel(List<Map<String, String>> productsList) {
    return Container(
      dartStyle: const DartStyle(
        padding: EdgeInsets.all('16px'),
        radius: '12px',
        background: '#ffffff',
        border: Border.all(color: '#e5e7eb'),
      ),
      children: [
        if (productsList.isEmpty)
          Text.p('No products found. Click "+ Add Product" to create one.', dartStyle: const DartStyle(color: '#6b7280'))
        else
          DataTable(
            columns: const [
              TableColumn(key: 'image', label: 'Image'),
              TableColumn(key: 'name', label: 'Product'),
              TableColumn(key: 'sku', label: 'SKU'),
              TableColumn(key: 'category', label: 'Category'),
              TableColumn(key: 'price', label: 'Price'),
              TableColumn(key: 'stock', label: 'Stock'),
              TableColumn(key: 'actions', label: 'Actions'),
            ],
            rows: [
              for (final prod in productsList)
                TableRowData(
                  key: prod['id'],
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
                        if (prod['image_url']?.isNotEmpty == true)
                          Image(src: prod['image_url']!, dartStyle: const DartStyle(width: '100%', height: '100%', objectFit: ObjectFit.cover))
                        else
                          Text.span('📦', dartStyle: const DartStyle(fontSize: '18px')),
                      ],
                    ),
                    'name': Text.strong(prod['name'] ?? ''),
                    'sku': prod['sku'] ?? '',
                    'category': prod['category'] ?? '',
                    'price': '\$${prod['price'] ?? '0.00'}',
                    'stock': prod['inventory'] ?? '0',
                    'actions': Row(
                      dartStyle: const DartStyle(gap: '8px'),
                      children: [
                        if (deletingId == prod['id']) ...[
                          Button(
                            child: 'Confirm',
                            onPressed: (_) => handleDelete(prod['id'] ?? ''),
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
                            onPressed: (_) => startEdit(prod),
                            variant: ButtonVariant.ghost,
                            tone: Tone.info,
                            dartStyle: const DartStyle(fontSize: '13px', padding: EdgeInsets.all('4px')),
                          ),
                          Button(
                            child: 'Delete',
                            onPressed: (_) => setState(() => deletingId = prod['id']),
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
