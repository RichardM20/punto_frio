import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:punto_frio_donde_angel/core/services/logger_service.dart';

import 'app_failure.dart';

/// Convierte excepciones de Firebase y genéricas en [AppFailure].
class FailureMapper {
  FailureMapper._();

  /// Mapea cualquier objeto lanzado a un [AppFailure] estable para la UI.
  static AppFailure fromAny(Object error, {StackTrace? stackTrace}) {
    final unboxed = _tryUnboxConvertedFutureError(error);
    if (unboxed != null && !identical(unboxed.error, error)) {
      return fromAny(
        unboxed.error,
        stackTrace: unboxed.stackTrace ?? stackTrace,
      );
    }

    if (error is AppFailure) {
      return error;
    }

    LoggerService.error(
      'FailureMapper',
      'Error mapeando excepción',
      'error: $error, stackTrace: $stackTrace',
    );
    // Manejo específico para errores de Autenticación
    if (error is FirebaseAuthException) {
      return _fromAuth(error);
    }
    // Manejo específico para errores de Firestore
    if (error is FirebaseException) {
      return _fromFirebase(error);
    }

    // Clasificación explícita de tipos no-Firebase para evitar mensajes en inglés.
    if (error is SocketException || error is TimeoutException) {
      return const NetworkFailure(
        'No se pudo conectar al servicio. Revisa tu internet e intenta de nuevo.',
      );
    }
    if (error is FormatException) {
      return const ValidationFailure('El formato de los datos no es válido.');
    }

    final text = _cleanExceptionPrefix(error.toString());
    final fromText = _mapKnownTextToFailure(text);
    return fromText ?? UnknownFailure(text);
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
  ///
  /// Política actual:
  /// - La UI recibe mensajes normalizados en español.
  /// - El mensaje/código real de Firebase se conserva en logs (LoggerService)
  ///   para depuración y soporte.
  static AppFailure _fromAuth(FirebaseAuthException e) {
    _logRawAuthError(e);
    switch (e.code) {
      case 'user-not-found':
        return AuthFailure('No existe una cuenta con este correo electrónico.');
      case 'wrong-password':
        return AuthFailure('La contraseña es incorrecta. Inténtalo de nuevo.');
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return AuthFailure(
          'Correo o contraseña inválidos. Verifica tus credenciales.',
        );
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
        return AuthFailure(
          'No fue posible validar tus credenciales. Intenta nuevamente.',
          code: e.code,
        );
    }
  }

  static String _cleanExceptionPrefix(String raw) {
    return raw.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  }

  /// Traduce mensajes crudos comunes a fallos de dominio con copy en español.
  static AppFailure? _mapKnownTextToFailure(String rawText) {
    final text = rawText.toLowerCase();

    // Índice compuesto Firestore (falta de índice en queries).
    if (text.contains('requires an index') ||
        text.contains('failed-precondition') && text.contains('index')) {
      return const ValidationFailure(
        'Falta configurar un índice en Firebase para esta consulta. '
        'Abre la consola del navegador para ver el enlace de creación.',
      );
    }

    // ValidationFailure
    if (text.contains('validation') ||
        text.contains('invalid') ||
        text.contains('required') ||
        text.contains('no existe') ||
        text.contains('no encontrado') ||
        text.contains('not found')) {
      return ValidationFailure(rawText);
    }

    // StockFailure
    if (text.contains('stock insuficiente') ||
        text.contains('insufficient stock')) {
      return StockFailure(rawText);
    }

    // PermissionFailure
    if (text.contains('permission') ||
        text.contains('permiso') ||
        text.contains('unauthorized') ||
        text.contains('forbidden')) {
      return const PermissionFailure(
        'No tienes permisos para realizar esta acción.',
      );
    }

    // NetworkFailure
    if (text.contains('network') ||
        text.contains('socket') ||
        text.contains('timeout') ||
        text.contains('unavailable') ||
        text.contains('connection')) {
      return const NetworkFailure(
        'Servicio temporalmente no disponible. Intenta de nuevo.',
      );
    }

    // AuthFailure
    if (text.contains('auth') ||
        text.contains('login') ||
        text.contains('credential') ||
        text.contains('contraseña') ||
        text.contains('password') ||
        text.contains('correo') ||
        text.contains('email')) {
      LoggerService.warning(
        'FailureMapper',
        'Fallback por texto auth: "$rawText"',
      );
      return const AuthFailure(
        'No fue posible autenticarte. Verifica tus credenciales e intenta de nuevo.',
      );
    }

    return null;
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

  /// Conserva en log técnico el mensaje real de Firebase Auth para diagnóstico.
  static void _logRawAuthError(FirebaseAuthException e) {
    LoggerService.warning(
      'FailureMapper',
      'FirebaseAuthException real -> code=${e.code}, message=${e.message ?? 'null'}',
    );
  }
}
