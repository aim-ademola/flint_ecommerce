import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/login_page.dart';


void main() {
  createFlintApp(
    '#app',
    pages: {'Login': (props) => LoginPage(props)},
  );
}
