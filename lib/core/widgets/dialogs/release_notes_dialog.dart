import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';

/// Muestra el modal de novedades de versión (una sola vez por `versionKey`).
Future<void> showReleaseNotesDialog({
  required AppReleaseNote note,
  required Future<void> Function() onAcknowledged,
}) {
  return Get.dialog<void>(
    ReleaseNotesDialog(
      note: note,
      onAcknowledged: onAcknowledged,
    ),
    barrierDismissible: false,
  );
}

/// Diálogo scrollable con bullets de novedades y confirmación «Entendido».
class ReleaseNotesDialog extends StatelessWidget {
  const ReleaseNotesDialog({
    super.key,
    required this.note,
    required this.onAcknowledged,
  });

  final AppReleaseNote note;
  final Future<void> Function() onAcknowledged;

  void _onAcknowledged() {
    unawaited(_acknowledgeAndClose());
  }

  Future<void> _acknowledgeAndClose() async {
    await onAcknowledged();
    if (Get.isDialogOpen ?? false) {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomAlertDialog(
      title: note.title,
      showCancelButton: false,
      saveButtonLabel: 'Entendido',
      onSave: _onAcknowledged,
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.5,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                'Estas son las mejoras de esta versión:',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              for (final item in note.items)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: AppDesignColors.primary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
