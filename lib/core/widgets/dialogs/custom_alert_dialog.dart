import 'dart:math' as math;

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
    final mediaQuery = MediaQuery.of(context);
    final visibleHeight = mediaQuery.size.height;
    final keyboardOpen = mediaQuery.viewInsets.bottom > 0;

    return _KeyboardStableDialogScope(
      child: Builder(
        builder: (scopedContext) {
          final contentMaxHeight = keyboardOpen
              ? math.max(120.0, visibleHeight - 180)
              : double.infinity;

          return AlertDialog(
            scrollable: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: AppDesignColors.surface,
            insetPadding: EdgeInsets.symmetric(
              horizontal: LayoutService.dialogMaxWidth(scopedContext),
              vertical: 24,
            ),
            title: Text(title ?? ''),
            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: LayoutService.dialogMaxW(scopedContext),
                maxHeight: contentMaxHeight,
              ),
              child: content,
            ),
            actionsAlignment: MainAxisAlignment.end,
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            actions: [
              DialogActionButtonRow(
                secondaryLabel: cancelButtonLabel ?? 'CANCELAR',
                primaryLabel: saveButtonLabel ?? 'GUARDAR',
                onSecondary: onCancel ?? () => Get.back(),
                onPrimary: onSave,
                isLoading: isLoading,
                showSecondary: showCancelButton,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Evita que el teclado encoja el diálogo en mobile y web móvil.
///
/// Fija el ancho lógico inicial, restaura la altura útil para el layout y
/// desplaza el modal hacia arriba con [MediaQuery.viewInsets].
class _KeyboardStableDialogScope extends StatefulWidget {
  const _KeyboardStableDialogScope({required this.child});

  final Widget child;

  @override
  State<_KeyboardStableDialogScope> createState() =>
      _KeyboardStableDialogScopeState();
}

class _KeyboardStableDialogScopeState extends State<_KeyboardStableDialogScope> {
  double? _stableScreenWidth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    if (_stableScreenWidth == null || width > _stableScreenWidth!) {
      _stableScreenWidth = width;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final viewInsets = mediaQuery.viewInsets;
    final stableWidth = _stableScreenWidth ?? mediaQuery.size.width;

    final layoutMediaQuery = mediaQuery.copyWith(
      viewInsets: EdgeInsets.zero,
      size: Size(
        stableWidth,
        mediaQuery.size.height + viewInsets.bottom,
      ),
    );

    return AnimatedPadding(
      padding: viewInsets,
      duration: mediaQuery.disableAnimations
          ? Duration.zero
          : kThemeAnimationDuration,
      curve: Curves.decelerate,
      child: MediaQuery(
        data: layoutMediaQuery,
        child: widget.child,
      ),
    );
  }
}
