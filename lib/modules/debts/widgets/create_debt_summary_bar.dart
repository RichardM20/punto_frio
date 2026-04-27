import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/debts_widgets.dart';

/// Barra inferior: total pactado, líneas y confirmación.
class CreateDebtSummaryBar extends GetView<CreateDebtController> {
  const CreateDebtSummaryBar({super.key});

  Future<void> _submitDebt(BuildContext context) async {
    final id = await controller.submitDebt();
    if (id != null && context.mounted) {
      if (Get.isDialogOpen ?? false) {
        Get.back<void>();
      }
      Get.back<void>();
      CustomSnackbar.showSuccess(
        title: 'Deuda creada',
        message: 'El inventario se actualizó.',
      );
      Get.toNamed<void>(Routes.debtDetailPath(id));
    }
  }

  String _selectedDebtorName() {
    return controller.debtors
            .firstWhereOrNull(
              (debtor) => debtor.id == controller.selectedDebtorId.value.trim(),
            )
            ?.name ??
        '';
  }

  Future<void> _confirmAndSubmitDebt(BuildContext context) async {
    final debtorName = _selectedDebtorName();

    final stockPreview = StockMovementService().buildStockPreview(
      controller.lines,
    );
    final totalUnitsToDeduct = stockPreview.fold<int>(
      0,
      (sum, item) => sum + item.unitsToDeduct,
    );
    final lines = controller.lines.toList();

    await Get.dialog<void>(
      Obx(
        () => CustomAlertDialog(
          title: 'Confirmar deuda',
          saveButtonLabel: 'CONFIRMAR',
          isLoading: controller.isSubmitting.value,
          onSave: () => _submitDebt(context),
          content: CreateDebtConfirmationDialogContent(
            debtorName: debtorName,
            lines: lines,
            stockPreview: stockPreview,
            totalAmountCop: controller.draftTotalCop,
            totalUnitsToDeduct: totalUnitsToDeduct,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Obx(() {
      final n = controller.lines.length;
      final total = controller.draftTotalCop;
      final canSubmit = controller.canSubmitDraft;

      return Material(
        elevation: 0,
        color: cs.surface,
        surfaceTintColor: Colors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border(
              top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                offset: const Offset(0, -6),
                blurRadius: 24,
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TOTAL PACTADO',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  n == 0
                                      ? 'Sin líneas'
                                      : '$n ${n == 1 ? 'línea' : 'líneas'}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            total.toCOP,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 26,
                              height: 32 / 26,
                              color: cs.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!canSubmit && n > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Selecciona un deudor para confirmar.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  PrimaryButton(
                    isLoading: controller.isSubmitting.value,
                    label: 'Confirmar',
                    icon: Icons.check_circle_outline,
                    color: cs.primary,
                    onPressed: canSubmit
                        ? () => _confirmAndSubmitDebt(context)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
