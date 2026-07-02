import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Diálogo modal sin acciones; solo envuelve [body] con estilo de carga bloqueante.
///
/// Usar con `Get.dialog(..., barrierDismissible: false)` mientras corre un `await`
/// antes de abrir otro modal o sheet. Ver `async-loading-feedback.mdc`.
class CustomLoadingDialog extends StatelessWidget {
  const CustomLoadingDialog({
    super.key,
    required this.body,
  });

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppDesignColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: body,
      ),
    );
  }
}

/// Contenido estándar: spinner + título + subtítulo opcional.
class AsyncLoadingDialogContent extends StatelessWidget {
  const AsyncLoadingDialogContent({
    super.key,
    required this.title,
    this.subtitle,
    this.progressSize = 36,
  });

  final String title;
  final String? subtitle;
  final double progressSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: progressSize,
          height: progressSize,
          child: const CircularProgressIndicator(
            strokeWidth: 3,
            color: AppDesignColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: AppDesignTextStyles.semiboldInter16(
            AppDesignColors.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// Abre modal de carga bloqueante antes de un `await` perceptible.
void showBlockingLoadingDialog({
  required String title,
  String? subtitle,
}) {
  Get.dialog<void>(
    CustomLoadingDialog(
      body: AsyncLoadingDialogContent(
        title: title,
        subtitle: subtitle,
      ),
    ),
    barrierDismissible: false,
  );
}

/// Cierra el modal abierto con [showBlockingLoadingDialog].
///
/// No usar [Get.isDialogOpen]: con un bottom sheet debajo GetX a veces no lo detecta.
void dismissBlockingLoadingDialog() {
  final overlay = Get.overlayContext;
  if (overlay == null) return;
  final navigator = Navigator.of(overlay);
  if (navigator.canPop()) {
    navigator.pop();
  }
}
