import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';

/// Paso de conciliación bancaria (saldo app vs esperado ledger).
class CloseShiftWizardBankReconciliationBody extends StatefulWidget {
  const CloseShiftWizardBankReconciliationBody({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  State<CloseShiftWizardBankReconciliationBody> createState() =>
      _CloseShiftWizardBankReconciliationBodyState();
}

class _CloseShiftWizardBankReconciliationBodyState
    extends State<CloseShiftWizardBankReconciliationBody> {
  @override
  void initState() {
    super.initState();
    widget.wizard.bankClosingController?.addListener(_refresh);
    widget.wizard.notesController.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.wizard.bankClosingController?.removeListener(_refresh);
    widget.wizard.notesController.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final wizard = widget.wizard;
    final controller = wizard.bankClosingController;
    if (controller == null) return const SizedBox.shrink();

    final variance = wizard.bankVarianceCop;
    final isError = variance != 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Compara el saldo de la app bancaria con lo registrado en el turno.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppDesignColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isError ? AppDesignColors.error : AppDesignColors.divider,
              width: isError ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      wizard.bankAccountName,
                      style: AppDesignTextStyles.boldInter16(
                        AppDesignColors.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isError
                          ? AppDesignColors.errorSurface
                          : AppDesignColors.successSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      wizard.bankVarianceBadgeLabel,
                      style: AppDesignTextStyles.semiboldInter11(
                        isError
                            ? AppDesignColors.error
                            : AppDesignColors.onSuccess,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Apertura (app): ${wizard.bankOpeningBalanceCop.toCOP}',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Esperado al cierre: ${wizard.bankExpectedClosingCop.toCOP}',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              PriceInputField(
                controller: controller,
                labelText: 'Saldo según app bancaria (COP)',
                validator: (_) => null,
              ),
            ],
          ),
        ),
        if (wizard.bankVariancesRequireNotes) ...[
          const SizedBox(height: 16),
          CustomTextField(
            controller: wizard.notesController,
            labelText: 'Notas (obligatorio si hay diferencia)',
            hintText: 'Explica la diferencia bancaria...',
            maxLines: 3,
            validator: (_) => null,
          ),
        ],
      ],
    );
  }
}

/// Resumen de diferencia bancaria para el pie del wizard.
class CloseShiftWizardBankReconciliationFooterSummary extends StatefulWidget {
  const CloseShiftWizardBankReconciliationFooterSummary({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  State<CloseShiftWizardBankReconciliationFooterSummary> createState() =>
      _CloseShiftWizardBankReconciliationFooterSummaryState();
}

class _CloseShiftWizardBankReconciliationFooterSummaryState
    extends State<CloseShiftWizardBankReconciliationFooterSummary> {
  @override
  void initState() {
    super.initState();
    widget.wizard.bankClosingController?.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.wizard.bankClosingController?.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final variance = widget.wizard.bankVarianceCop;
    final varianceColor = variance == 0
        ? AppDesignColors.onSurface
        : AppDesignColors.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Diferencia bancaria:',
            style: AppDesignTextStyles.semiboldInter14(
              AppDesignColors.onSurface,
            ),
          ),
          Text(
            variance.toCOP,
            style: AppDesignTextStyles.extraBoldManrope22(varianceColor),
          ),
        ],
      ),
    );
  }
}
