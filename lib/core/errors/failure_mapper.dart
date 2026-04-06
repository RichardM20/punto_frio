import 'package:firebase_core/firebase_core.dart';

import 'app_failure.dart';

/// Convierte excepciones de Firebase y genéricas en [AppFailure].
class FailureMapper {
  FailureMapper._();

  /// Mapea cualquier objeto lanzado a un [AppFailure] estable para la UI.
  static AppFailure fromAny(Object error, {StackTrace? stackTrace}) {
    if (error is AppFailure) {
      return error;
    }
    if (error is FirebaseException) {
      return _fromFirebase(error);
    }
    final text = error.toString();
    if (text.contains('Stock insuficiente')) {
      return StockFailure(_cleanExceptionPrefix(text));
    }
    return UnknownFailure(_cleanExceptionPrefix(text));
  }

  static AppFailure _fromFirebase(FirebaseException e) {
    final msg = e.message ?? e.code;
    switch (e.code) {
      case 'permission-denied':
        return PermissionFailure(
          'No tienes permiso para realizar esta acción.',
          code: e.code,
        );
      case 'unavailable':
      case 'deadline-exceeded':
      case 'resource-exhausted':
        return NetworkFailure(
          'Servicio temporalmente no disponible. Intenta de nuevo.',
          code: e.code,
        );
      case 'not-found':
        return ValidationFailure(
          'No se encontró el recurso solicitado.',
          code: e.code,
        );
      case 'failed-precondition':
      case 'aborted':
        return ValidationFailure(msg, code: e.code);
      default:
        return UnknownFailure(msg, code: e.code);
    }
  }

  static String _cleanExceptionPrefix(String raw) {
    return raw.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  }
}
