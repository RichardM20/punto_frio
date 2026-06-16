import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class CustomAlertDialog extends StatelessWidget {
  const CustomAlertDialog({
    super.key,
    required this.title,
    required this.content,
    this.isLoading = false,
    this.onSave,
    this.onCancel,
    this.saveButtonLabel,
    this.cancelButtonLabel,
    this.showCancelButton = true,
  });
  final String? title;
  final Widget? content;
  final VoidCallback? onSave;
  final VoidCallback? onCancel;
  final String? saveButtonLabel;
  final String? cancelButtonLabel;
  final bool isLoading;

  /// Si es `false`, solo se muestra la acción principal (p. ej. «Entendido»).
  final bool showCancelButton;
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: AppDesignColors.surface,
      insetPadding: EdgeInsets.symmetric(
        horizontal: LayoutService.dialogMaxWidth(context),
        vertical: 24,
      ),
      title: Text(title ?? ''),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: LayoutService.dialogMaxW(context),
        ),
        child: content,
      ),
      actions: [
        if (showCancelButton)
          SizedBox(
            width: 140,
            child: OutlinedPrimaryButton(
              label: cancelButtonLabel ?? 'CANCELAR',
              icon: Icons.close,
              onPressed: isLoading ? null : (onCancel ?? () => Get.back()),
            ),
          ),
        SizedBox(
          width: 140,
          child: PrimaryButton(
            isLoading: isLoading,
            label: saveButtonLabel ?? 'GUARDAR',
            icon: Icons.save,
            onPressed: onSave,
          ),
        ),
      ],
    );
  }
}
