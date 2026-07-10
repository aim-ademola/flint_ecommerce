const commerceCategories = [
  {'id': 'cat-bags', 'name': 'Bags', 'slug': 'bags'},
  {'id': 'cat-desk', 'name': 'Desk', 'slug': 'desk'},
  {'id': 'cat-travel', 'name': 'Travel', 'slug': 'travel'},
];

const commerceProducts = [
  {
    'id': 'prod-arc-backpack',
    'name': 'Arc Everyday Backpack',
    'sku': 'FC-BAG-001',
    'category': 'Bags',
    'status': 'active',
    'price': 128,
    'currency': 'USD',
    'inventory': 42,
    'rating': 4.8,
  },
  {
    'id': 'prod-focus-lamp',
    'name': 'Focus Desk Lamp',
    'sku': 'FC-DSK-014',
    'category': 'Desk',
    'status': 'active',
    'price': 84,
    'currency': 'USD',
    'inventory': 18,
    'rating': 4.7,
  },
  {
    'id': 'prod-travel-kit',
    'name': 'Modular Travel Kit',
    'sku': 'FC-TRV-021',
    'category': 'Travel',
    'status': 'draft',
    'price': 64,
    'currency': 'USD',
    'inventory': 9,
    'rating': 4.6,
  },
];

const commerceOrders = [
  {
    'id': 'ord-1001',
    'number': 'FC-1001',
    'customerName': 'Maya Okafor',
    'status': 'paid',
    'fulfillmentStatus': 'packed',
    'total': 212,
    'currency': 'USD',
    'createdAt': '2026-07-08T08:10:00Z',
  },
  {
    'id': 'ord-1002',
    'number': 'FC-1002',
    'customerName': 'Jon Bell',
    'status': 'pending',
    'fulfillmentStatus': 'unfulfilled',
    'total': 128,
    'currency': 'USD',
    'createdAt': '2026-07-08T09:20:00Z',
  },
  {
    'id': 'ord-1003',
    'number': 'FC-1003',
    'customerName': 'Aisha Reed',
    'status': 'refunded',
    'fulfillmentStatus': 'returned',
    'total': 64,
    'currency': 'USD',
    'createdAt': '2026-07-07T16:45:00Z',
  },
];

const adminNavigationItems = [
  {'label': 'Dashboard', 'route': '/admin', 'permission': 'orders.view'},
  {'label': 'Products', 'route': '/admin/products', 'permission': 'products.view'},
  {'label': 'Categories', 'route': '/admin/categories', 'permission': 'categories.view'},
  {'label': 'Blogs', 'route': '/admin/blogs', 'permission': 'blogs.view'},
  {'label': 'Orders', 'route': '/admin/orders', 'permission': 'orders.view'},
  {'label': 'Users', 'route': '/admin/users', 'permission': 'users.view'},
  {'label': 'Coupons', 'route': '/admin/coupons', 'permission': 'orders.view'},
  {'label': 'Inbox', 'route': '/admin/chat', 'permission': 'support.view'},
];

const commerceWorkflows = [
  {
    'title': 'New order review',
    'description': 'Validate payment, reserve stock, and assign fulfillment.',
    'state': 'Ready',
  },
  {
    'title': 'Catalog publishing',
    'description': 'Draft product data, upload media, and schedule releases.',
    'state': 'Reusable UI',
  },
  {
    'title': 'Customer support',
    'description': 'Review customer context before issuing refunds or credits.',
    'state': 'API-backed',
  },
];
