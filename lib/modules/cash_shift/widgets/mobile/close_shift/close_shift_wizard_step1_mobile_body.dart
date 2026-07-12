import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';

/// Paso 1 del wizard — cards por cuenta con filas tipadas (Stitch mobile 08).
class CloseShiftWizardStep1MobileBody extends StatelessWidget {
  const CloseShiftWizardStep1MobileBody({
    super.key,
    required this.wizard,
  });

  final CloseCashShiftWizardController wizard;

  @override
  Widget build(BuildContext context) {
    final ledger = wizard.ledger;
    final shift = CashShiftController.to.currentOpenShift.value;
    final excluded = shift == null
        ? const <String>{}
        : cashShiftLedgerExcludedAccountIds(shift);
    final rows = CloseShiftLedgerTableUtils.buildRows(
      ledger: ledger,
      mainAccountId: shift?.mainAccountId,
      excludeAccountIds: excluded,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Revisa los movimientos de hoy antes de proceder al conteo físico.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        ...rows.map(
          (row) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _AccountSummaryCard(row: row),
          ),
        ),
      ],
    );
  }
}

class _AccountSummaryCard extends StatelessWidget {
  const _AccountSummaryCard({required this.row});

  final CloseShiftLedgerTableRow row;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 20,
                color: AppDesignColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  row.accountName,
                  style: AppDesignTextStyles.boldInter16(
                    AppDesignColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _movementRow('Apertura', row.openingCop),
          if (row.salesCop > 0)
            _movementRow(
              '+ Ventas',
              row.salesCop,
              valueColor: AppDesignColors.onWarning,
            ),
          if (row.incomeCop != 0)
            _movementRow(
              '+ Ingresos',
              row.incomeCop,
              valueColor: row.incomeCop < 0 ? AppDesignColors.error : null,
              signedDisplay: true,
            ),
          if (row.expensesCop > 0)
            _movementRow(
              '- Gastos',
              row.expensesCop,
              valueColor: AppDesignColors.error,
              negativeDisplay: true,
            ),
          if (row.purchasesCop > 0)
            _movementRow(
              '- Compras',
              row.purchasesCop,
              valueColor: AppDesignColors.error,
              negativeDisplay: true,
            ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Esperado:',
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
              Text(
                row.expectedCop.toCOP,
                style: AppDesignTextStyles.boldInter16(
                  AppDesignColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _movementRow(
    String label,
    int amountCop, {
    Color? valueColor,
    bool negativeDisplay = false,
    bool signedDisplay = false,
  }) {
    final value = signedDisplay
        ? formatSignedMovementCop(amountCop)
        : negativeDisplay
        ? '-${amountCop.toCOP}'
        : amountCop.toCOP;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: AppDesignTextStyles.semiboldInter14(
              valueColor ?? AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pie del paso 1 mobile: total esperado + referencia de turno.
class CloseShiftWizardStep1MobileFooterSummary extends StatelessWidget {
  const CloseShiftWizardStep1MobileFooterSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final wizard = CloseCashShiftWizardController.to;
    final shift = CashShiftController.to.currentOpenShift.value;
    final ref = CloseShiftWizardDisplayUtils.shiftReferenceLabel(shift?.id);
    final excluded = shift == null
        ? const <String>{}
        : cashShiftLedgerExcludedAccountIds(shift);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL ESPERADO',
                      style: AppDesignTextStyles.semiboldInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      cashShiftDisplayTotalExpectedCop(
                        ledger: wizard.ledger,
                        excludeAccountIds: excluded,
                      ).toCOP,
                      style: AppDesignTextStyles.extraBoldManrope26(
                        AppDesignColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (ref.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                ref,
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
