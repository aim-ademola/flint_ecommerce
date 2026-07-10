import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/blog_detail_page.dart';


void main() {
  createFlintApp(
    '#app',
    pages: {'BlogDetail': (props) => BlogDetailPage(props)},
  );
}
