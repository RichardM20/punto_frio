// Configuración de URL en web (sin `#`); en VM/móvil no hace nada.
export 'web_url_strategy_stub.dart'
    if (dart.library.html) 'web_url_strategy_web.dart';
