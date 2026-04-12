import 'package:flutter_web_plugins/url_strategy.dart';

/// En compilación **web**, usa rutas tipo `/login` en lugar de `/#/login`.
void configureWebUrlStrategy() {
  usePathUrlStrategy();
}
