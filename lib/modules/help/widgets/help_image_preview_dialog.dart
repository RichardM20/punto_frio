import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Abre un diálogo con la ilustración ampliada y zoom ([InteractiveViewer]).
void showHelpIllustrationDialog(
  BuildContext context, {
  required String assetPath,
  String? caption,
}) {
  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => HelpImagePreviewDialog(
      assetPath: assetPath,
      caption: caption,
    ),
  );
}

/// Vista ampliada de una captura de ayuda.
class HelpImagePreviewDialog extends StatelessWidget {
  const HelpImagePreviewDialog({
    super.key,
    required this.assetPath,
    this.caption,
  });

  final String assetPath;
  final String? caption;

  static const double _maxImageHeight = 520;

  @override
  Widget build(BuildContext context) {
    final maxW = LayoutService.dialogMaxW(context);

    return AlertDialog(
      backgroundColor: AppDesignColors.surface,
      insetPadding: EdgeInsets.symmetric(
        horizontal: LayoutService.dialogMaxWidth(context),
        vertical: 24,
      ),
      title: Text(
        'Ilustración',
        style: AppDesignTextStyles.boldInter16(AppDesignColors.onSurface),
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: AppDesignColors.borderSubtle),
                  color: AppDesignColors.background,
                ),
                child: SizedBox(
                  height: _maxImageHeight,
                  width: maxW,
                  child: InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4,
                    child: Center(
                      child: Image.asset(
                        assetPath,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (caption != null && caption!.trim().isNotEmpty)
              Text(
                caption!,
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            Text(
              'Pellizca o usa la rueda del ratón para acercar.',
              style: AppDesignTextStyles.regularInter11(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.end,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      actions: [
        DialogActionButtonRow(
          primaryLabel: 'Cerrar',
          secondaryLabel: '',
          showSecondary: false,
          onPrimary: () => Get.back<void>(),
        ),
      ],
    );
  }
}
