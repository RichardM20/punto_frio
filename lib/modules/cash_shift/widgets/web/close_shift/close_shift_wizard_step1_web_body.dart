import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart';

/// Paso 1 del wizard — tabla horizontal (web).
class CloseShiftWizardStep1WebBody extends StatelessWidget {
  const CloseShiftWizardStep1WebBody({super.key, required this.wizard});

  final CloseCashShiftWizardController wizard;

  @override
  Widget build(BuildContext context) {
    final ledger = wizard.ledger;
    final shift = CashShiftController.to.currentOpenShift.value;
    final excluded = shift == null
        ? const <String>{}
        : cashShiftLedgerExcludedAccountIds(shift);
    final tableRows = CloseShiftLedgerTableUtils.buildRows(
      ledger: ledger,
      mainAccountId: shift?.mainAccountId,
      excludeAccountIds: excluded,
    );
    final totals = CloseShiftLedgerTableUtils.buildTotals(tableRows);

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
        LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Center(
                    child: DataTable(
                      clipBehavior: Clip.antiAlias,
                      columnSpacing: 16,
                      horizontalMargin: 16,
                      border: TableBorder.all(
                        color: AppDesignColors.divider,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      headingRowColor: WidgetStateProperty.all(
                        AppDesignColors.surfaceContainerLow,
                      ),
                      columns: const [
                        DataColumn(label: Text('Cuenta')),
                        DataColumn(label: Text('Apertura')),
                        DataColumn(label: Text('+Ventas')),
                        DataColumn(label: Text('+Ingresos')),
                        DataColumn(label: Text('-Gastos')),
                        DataColumn(label: Text('-Compras')),
                        DataColumn(label: Text('Esperado')),
                      ],
                      rows: [
                        ...tableRows.map((row) => _buildDataRow(row)),
                        _buildDataRow(totals, isTotal: true),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppDesignColors.primaryExtraLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL ESPERADO',
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.primaryDark,
                ),
              ),
              Text(
                cashShiftDisplayTotalExpectedCop(
                  ledger: ledger,
                  excludeAccountIds: excluded,
                ).toCOP,
                style: AppDesignTextStyles.extraBoldManrope26(
                  AppDesignColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        if (shift != null) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              CloseShiftWizardDisplayUtils.shiftReferenceLabel(shift.id),
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }

  DataRow _buildDataRow(CloseShiftLedgerTableRow row, {bool isTotal = false}) {
    final nameStyle = isTotal
        ? AppDesignTextStyles.boldInter14(AppDesignColors.onSurface)
        : AppDesignTextStyles.semiboldInter14(AppDesignColors.onSurface);
    final amountStyle = isTotal
        ? AppDesignTextStyles.extraBoldInter16(AppDesignColors.primaryDark)
        : AppDesignTextStyles.regularInter14(AppDesignColors.onSurface);

    return DataRow(
      color: isTotal
          ? WidgetStateProperty.all(AppDesignColors.primaryExtraLight)
          : null,
      cells: [
        DataCell(
          row.isMainAccount && !isTotal
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(row.accountName, style: nameStyle),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesignColors.primaryExtraLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'CAJA MAYOR',
                        style: AppDesignTextStyles.semiboldInter11(
                          AppDesignColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                )
              : Text(row.accountName, style: nameStyle),
        ),
        DataCell(Text(row.openingCop.toCOP, style: amountStyle)),
        DataCell(Text(row.salesCop.toCOP, style: amountStyle)),
        DataCell(Text(formatSignedMovementCop(row.incomeCop), style: amountStyle)),
        DataCell(Text(row.expensesCop.toCOP, style: amountStyle)),
        DataCell(Text(row.purchasesCop.toCOP, style: amountStyle)),
        DataCell(
          Text(
            row.expectedCop.toCOP,
            style: isTotal
                ? AppDesignTextStyles.extraBoldInter16(
                    AppDesignColors.primaryDark,
                  )
                : AppDesignTextStyles.boldInter14(AppDesignColors.onSurface),
          ),
        ),
      ],
    );
  }
}
