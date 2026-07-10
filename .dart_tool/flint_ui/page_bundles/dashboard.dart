import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/dashboard_page.dart';
import 'package:flint_commerce_starter/ui/styles/app_root_design.dart';

void main() {
  createFlintApp(
    '#app',
    pages: {'Dashboard': (props) => DashboardPage(props)},
    rootDesign: appRootDesign,
  );
}
