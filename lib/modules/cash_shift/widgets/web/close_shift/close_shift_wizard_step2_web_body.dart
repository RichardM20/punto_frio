import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';

/// Paso 2 del wizard — tabla de arqueo (Stitch web 09).
class CloseShiftWizardStep2WebBody extends StatefulWidget {
  const CloseShiftWizardStep2WebBody({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  State<CloseShiftWizardStep2WebBody> createState() =>
      _CloseShiftWizardStep2WebBodyState();
}

class _CloseShiftWizardStep2WebBodyState
    extends State<CloseShiftWizardStep2WebBody> {
  @override
  void initState() {
    super.initState();
    for (final controller in widget.wizard.countedControllers.values) {
      controller.addListener(_refresh);
    }
    widget.wizard.notesController.addListener(_refresh);
  }

  @override
  void dispose() {
    for (final controller in widget.wizard.countedControllers.values) {
      controller.removeListener(_refresh);
    }
    widget.wizard.notesController.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final wizard = widget.wizard;
    final totalVariance = wizard.totalVarianceCop;
    final varianceColor = totalVariance == 0
        ? AppDesignColors.onSurface
        : AppDesignColors.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ingresa el dinero físico encontrado en cada caja.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppDesignColors.divider),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2.2),
                1: FlexColumnWidth(1.4),
                2: FlexColumnWidth(1.8),
                3: FlexColumnWidth(1.4),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: AppDesignColors.surfaceContainerLow,
                  ),
                  children: [
                    _headerCell('CUENTA'),
                    _headerCell('ESPERADO'),
                    _headerCell('CONTADO'),
                    _headerCell('DIFERENCIA'),
                  ],
                ),
                ...wizard.arqueoAccountLedgers.map((account) {
                  final variance = wizard.varianceFor(account.accountId);
                  return TableRow(
                    children: [
                      _bodyCell(
                        Text(
                          account.accountName,
                          style: AppDesignTextStyles.semiboldInter14(
                            AppDesignColors.onSurface,
                          ),
                        ),
                      ),
                      _bodyCell(
                        Text(
                          wizard.expectedFor(account.accountId).toCOP,
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurface,
                          ),
                        ),
                      ),
                      _bodyCell(
                        SizedBox(
                          width: 160,
                          child: PriceInputField(
                            controller:
                                wizard.countedControllers[account.accountId]!,
                            labelText: 'Contado',
                            validator: (_) => null,
                          ),
                        ),
                      ),
                      _bodyCell(_varianceBadge(variance)),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
        if (wizard.cashVariancesRequireNotes) ...[
          const SizedBox(height: 16),
          CustomTextField(
            controller: wizard.notesController,
            labelText: 'Notas (obligatorio si hay diferencia)',
            hintText: 'Explica la diferencia en el arqueo...',
            maxLines: 3,
            validator: (_) => null,
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: totalVariance == 0
                ? AppDesignColors.surfaceContainerLow
                : AppDesignColors.errorSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: totalVariance == 0
                  ? AppDesignColors.divider
                  : AppDesignColors.error.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Diferencia total:',
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
              Text(
                totalVariance.toCOP,
                style: AppDesignTextStyles.extraBoldManrope22(varianceColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _headerCell(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        label,
        style: AppDesignTextStyles.semiboldInter12(
          AppDesignColors.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _bodyCell(Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: child,
    );
  }

  Widget _varianceBadge(int variance) {
    if (variance == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppDesignColors.successSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Cuadra',
          style: AppDesignTextStyles.semiboldInter11(
            AppDesignColors.onSuccess,
          ),
        ),
      );
    }

    final label = variance > 0
        ? 'Sobrante +${variance.toCOP}'
        : 'Faltante ${variance.toCOP}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppDesignColors.errorSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppDesignTextStyles.semiboldInter11(AppDesignColors.error),
      ),
    );
  }
}
