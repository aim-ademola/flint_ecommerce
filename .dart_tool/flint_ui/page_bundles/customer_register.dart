import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/customer_register_page.dart';


void main() {
  createFlintApp(
    '#app',
    pages: {'CustomerRegister': (props) => CustomerRegisterPage(props)},
  );
}
