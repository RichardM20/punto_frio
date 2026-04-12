import 'package:flutter/foundation.dart';

/// Servicio centralizado de logging para la aplicación.
///
/// Proporciona logging estructurado con contexto y categorización por severidad.
/// Facilita el debugging, mantenimiento y trazabilidad de eventos.
///
/// Uso típico:
/// ```dart
/// LoggerService.info('AuthController', 'Usuario autenticado');
/// LoggerService.error('FirebaseService', 'Error de conexión', error);
/// ```
class LoggerService {
  /// Log de información general.
  ///
  /// [tag] - Identificador del módulo/componente (ej: 'InventoryController')
  /// [message] - Mensaje descriptivo del evento
  static void info(String tag, String message) {
    _log('ℹ️', tag, message);
  }

  /// Log de error con información adicional opcional.
  ///
  /// [tag] - Identificador del módulo/componente
  /// [message] - Descripción del error
  /// [error] - Objeto de error opcional para más detalles
  static void error(String tag, String message, [dynamic error]) {
    final fullMessage = error != null ? '$message\nError: $error' : message;
    _log('❌', tag, fullMessage);
  }

  /// Log de operación exitosa.
  ///
  /// [tag] - Identificador del módulo/componente
  /// [message] - Mensaje de éxito
  static void success(String tag, String message) {
    _log('✅', tag, message);
  }

  /// Log de advertencia.
  ///
  /// [tag] - Identificador del módulo/componente
  /// [message] - Mensaje de advertencia
  static void warning(String tag, String message) {
    _log('⚠️', tag, message);
  }

  /// Log de debug (solo en modo debug).
  ///
  /// [tag] - Identificador del módulo/componente
  /// [message] - Mensaje de debug
  static void debug(String tag, String message) {
    if (kDebugMode) {
      _log('🐛', tag, message);
    }
  }

  /// Método privado para formatear y imprimir logs.
  static void _log(String emoji, String tag, String message) {
    debugPrint('$emoji [$tag] $message');
  }
}
