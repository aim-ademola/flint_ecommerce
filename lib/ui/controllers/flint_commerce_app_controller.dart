import 'package:flint_dart/flint_ui.dart';

import '../page_registry.dart';
import '../styles/app_root_design.dart';

class FlintCommerceAppController {
  const FlintCommerceAppController({
    String mountSelector = '#app',
  }) : _mountSelector = mountSelector;

  final String _mountSelector;

  String get mountSelector => _mountSelector;

  PageRegistry get registry => componentRegistry;

  RootDesign get rootDesign => appRootDesign;

  void boot() {
    createFlintApp(
      mountSelector,
      registry: registry,
      rootDesign: rootDesign,
    );
  }
}
