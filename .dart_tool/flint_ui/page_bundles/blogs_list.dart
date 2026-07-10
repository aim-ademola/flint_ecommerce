import 'package:flint_ui/flint_ui.dart';
import 'package:flint_commerce_starter/ui/pages/blogs_list_page.dart';


void main() {
  createFlintApp(
    '#app',
    pages: {'BlogsList': (props) => BlogsListPage(props)},
  );
}
