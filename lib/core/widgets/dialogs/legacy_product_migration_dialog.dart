import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/actions/run_legacy_product_migration.dart';

/// Modal bloqueante: el dueño debe migrar productos legacy una sola vez por versión.
Future<void> showLegacyProductMigrationDialog({
  required Future<void> Function() onCompleted,
}) {
  return Get.dialog<void>(
    LegacyProductMigrationDialog(onCompleted: onCompleted),
    barrierDismissible: false,
  );
}

/// Diálogo que ejecuta [executeLegacyProductMigration] y cierra al terminar bien.
class LegacyProductMigrationDialog extends StatefulWidget {
  const LegacyProductMigrationDialog({
    super.key,
    required this.onCompleted,
  });

  final Future<void> Function() onCompleted;

  @override
  State<LegacyProductMigrationDialog> createState() =>
      _LegacyProductMigrationDialogState();
}

class _LegacyProductMigrationDialogState
    extends State<LegacyProductMigrationDialog> {
  bool _isMigrating = false;

  Future<void> _onMigrate() async {
    if (_isMigrating) return;
    setState(() => _isMigrating = true);
    try {
      final result = await executeLegacyProductMigration();
      if (result == null) {
        CustomSnackbar.showFailure(
          const PermissionFailure(
            'Solo el dueño puede migrar productos a configurable.',
          ),
        );
        return;
      }
      await widget.onCompleted();
      if (Get.isDialogOpen ?? false) {
        Get.back<void>();
      }
      showLegacyProductMigrationResultSnackbars(result);
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      if (mounted) setState(() => _isMigrating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomAlertDialog(
      title: 'Actualización de productos',
      showCancelButton: false,
      isLoading: _isMigrating,
      saveButtonLabel: 'MIGRAR PRODUCTOS',
      onSave: _isMigrating ? null : () => unawaited(_onMigrate()),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Esta versión usa el formato configurable para todos los productos. '
            'Debes ejecutar la migración una sola vez antes de seguir operando.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          Text(
            'La operación convierte productos antiguos al nuevo formato y elimina '
            'campos legacy (prices, costPerBoxCOP, …). Es segura y puedes repetirla '
            'después desde Inventario → Productos si hace falta.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurface,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.primary),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: AppDesignColors.primary,
                  ),
                  Expanded(
                    child: Text(
                      'Pulsa «Migrar productos» para continuar. Este paso es obligatorio '
                      'y solo se muestra una vez.',
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceStrong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
