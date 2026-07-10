import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/admin_users_page.dart';


void main() {
  createFlintApp(
    '#app',
    pages: {'AdminUsers': (props) => AdminUsersPage(props)},
  );
}
