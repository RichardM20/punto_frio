import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';

class CustomSnackbar {
  /// Muestra un mensaje de éxito con fondo verde
  static void showSuccess({required String title, required String message}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppDesignColors.successSnackbar,
      colorText: AppDesignColors.onPrimary,
      icon: const Icon(Icons.check_circle, color: AppDesignColors.onPrimary),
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
      backgroundColor: AppDesignColors.errorSnackbar,
      colorText: AppDesignColors.onPrimary,
      icon: const Icon(Icons.error, color: AppDesignColors.onPrimary),
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
      duration: const Duration(seconds: 4),
      snackStyle: SnackStyle.FLOATING,
      mainButton: TextButton(
        onPressed: () => Get.back(),
        child: Text(
          'CERRAR',
          style: AppDesignTextStyles.semiboldInter12(AppDesignColors.onPrimary),
        ),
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
      backgroundColor: AppDesignColors.infoSnackbar,
      colorText: AppDesignColors.onPrimary,
      icon: const Icon(Icons.info, color: AppDesignColors.onPrimary),
      margin: const EdgeInsets.all(15),
    );
  }
}
