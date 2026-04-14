import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'app_failure.dart';

/// Convierte excepciones de Firebase y genéricas en [AppFailure].
class FailureMapper {
  FailureMapper._();

  /// Mapea cualquier objeto lanzado a un [AppFailure] estable para la UI.
  static AppFailure fromAny(Object error, {StackTrace? stackTrace}) {
    final unboxed = _tryUnboxConvertedFutureError(error);
    if (unboxed != null && !identical(unboxed.error, error)) {
      return fromAny(unboxed.error, stackTrace: unboxed.stackTrace ?? stackTrace);
    }

    debugPrint('[FailureMapper] error: $error, stackTrace: $stackTrace');
    if (error is AppFailure) {
      return error;
    }
    // Manejo específico para errores de Autenticación
    if (error is FirebaseAuthException) {
      return _fromAuth(error);
    }
    // Manejo específico para errores de Firestore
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

  /// Mapea errores específicos de Firebase Auth
  static AppFailure _fromAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AuthFailure('No existe una cuenta con este correo electrónico.');
      case 'wrong-password':
        return AuthFailure('La contraseña es incorrecta. Inténtalo de nuevo.');
      case 'user-disabled':
        return AuthFailure('Esta cuenta ha sido deshabilitada.');
      case 'invalid-email':
        return AuthFailure('El formato del correo electrónico no es válido.');
      case 'email-already-in-use':
        return AuthFailure('Este correo ya está registrado en otra cuenta.');
      case 'weak-password':
        return AuthFailure(
          'La contraseña es muy débil. Usa al menos 6 caracteres.',
        );
      case 'operation-not-allowed':
        return AuthFailure(
          'El inicio de sesión con correo no está habilitado.',
        );
      case 'too-many-requests':
        return AuthFailure('Demasiados intentos fallidos. Intenta más tarde.');
      case 'network-request-failed':
        return NetworkFailure(
          'No hay conexión a internet para iniciar sesión.',
        );

      default:
        return AuthFailure(e.message ?? 'Error de autenticación: ${e.code}');
    }
  }

  static String _cleanExceptionPrefix(String raw) {
    return raw.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  }

  /// En Web, Firestore puede encapsular errores Dart en "converted Future".
  ///
  /// Si aparece ese contenedor, recupera `error` y `stack` internos para poder
  /// mapear el fallo real (p. ej. [ValidationFailure]) y no un "UnknownFailure".
  static ({Object error, StackTrace? stackTrace})?
  _tryUnboxConvertedFutureError(Object error) {
    final raw = error.toString();
    if (!raw.contains('converted Future')) return null;

    try {
      final dynamic boxed = error;
      final dynamic innerError = boxed.error;
      final dynamic innerStack = boxed.stack;
      if (innerError is! Object) return null;
      return (
        error: innerError,
        stackTrace: innerStack is StackTrace
            ? innerStack
            : (innerStack is String ? StackTrace.fromString(innerStack) : null),
      );
    } catch (_) {
      return null;
    }
  }
}
