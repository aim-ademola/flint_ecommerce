import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/admin_categories_page.dart';


void main() {
  createFlintApp(
    '#app',
    pages: {'AdminCategories': (props) => AdminCategoriesPage(props)},
  );
}
