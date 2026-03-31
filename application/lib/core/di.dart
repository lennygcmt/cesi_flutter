import 'package:provider/single_child_widget.dart';
import 'package:mon_app/features/auth/auth_di.dart';

class DependencyInjection {
  static List<SingleChildWidget> get allProviders => [
        ...AuthDependencyInjection.allProviders,
      ];
}
