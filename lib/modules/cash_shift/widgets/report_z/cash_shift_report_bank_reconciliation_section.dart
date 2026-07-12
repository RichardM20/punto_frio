import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Bloque de conciliación bancaria en preview del Reporte Z (mobile y web).
class CashShiftReportBankReconciliationSection extends StatelessWidget {
  const CashShiftReportBankReconciliationSection({
    super.key,
    required this.reconciliation,
    this.compact = false,
  });

  final CashShiftReportBankReconciliation reconciliation;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final varianceColor = reconciliation.isSquared
        ? AppDesignColors.onSuccess
        : AppDesignColors.error;
    final badge = CashShiftReportDisplayUtils.varianceBadge(
      reconciliation.varianceCop,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                reconciliation.accountName,
                style: compact
                    ? AppDesignTextStyles.semiboldInter14(
                        AppDesignColors.onSurface,
                      )
                    : AppDesignTextStyles.boldInter16(
                        AppDesignColors.onSurface,
                      ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badge.$2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge.$1,
                style: AppDesignTextStyles.semiboldInter11(badge.$3),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 12 : 16),
        _row('Apertura (app)', reconciliation.openingBalanceCop.toCOP),
        _row('Neto del día (según movimientos)', reconciliation.netMovementCop.toCOP),
        _row('Esperado al cierre', reconciliation.expectedClosingCop.toCOP),
        _row('Saldo app al cierre', reconciliation.closingBalanceCop.toCOP),
        _row(
          'Diferencia',
          formatCashShiftVarianceDifferenceCop(reconciliation.varianceCop),
          valueColor: varianceColor,
          emphasize: true,
        ),
      ],
    );
  }

  Widget _row(
    String label,
    String value, {
    Color? valueColor,
    bool emphasize = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: emphasize
                ? AppDesignTextStyles.semiboldInter14(
                    valueColor ?? AppDesignColors.onSurface,
                  )
                : AppDesignTextStyles.regularInter14(
                    valueColor ?? AppDesignColors.onSurface,
                  ),
          ),
        ],
      ),
    );
  }
}
