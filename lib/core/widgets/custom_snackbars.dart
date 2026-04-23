import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';

class CustomSnackbar {
  /// Muestra un mensaje de éxito con fondo verde
  static void showSuccess({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color.fromRGBO(76, 175, 80, 0.8),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
      duration: const Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
    );
  }

  /// Muestra un mensaje de error con fondo rojo
  static void showError({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color.fromRGBO(255, 82, 82, .9),
      colorText: Colors.white,
      icon: const Icon(Icons.error, color: Colors.white),
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
      duration: const Duration(seconds: 4),
      snackStyle: SnackStyle.FLOATING,
      mainButton: TextButton(
        onPressed: () => Get.back(),
        child: const Text('CERRAR', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  /// Muestra un error de dominio con título según el tipo de [AppFailure].
  static void showFailure(AppFailure failure) {
    showError(title: _titleForFailure(failure), message: failure.message);
  }

  static String _titleForFailure(AppFailure failure) {
    if (failure is NetworkFailure) return 'Conexión';
    if (failure is PermissionFailure) return 'Permisos';
    if (failure is AuthFailure) return 'Autenticación';
    if (failure is ValidationFailure) return 'Validación';
    if (failure is StockFailure) return 'Inventario';
    if (failure is UnknownFailure) return 'Error';
    return 'Error';
  }

  /// Muestra un mensaje informativo o de advertencia (opcional)
  static void showInfo({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blueGrey,
      colorText: Colors.white,
      icon: const Icon(Icons.info, color: Colors.white),
      margin: const EdgeInsets.all(15),
    );
  }
}
