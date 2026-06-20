import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Chips de ventas, gastos y neto del turno abierto (mobile).
class CashShiftOpenKpiChips extends StatelessWidget {
  const CashShiftOpenKpiChips({
    super.key,
    required this.salesTotalCop,
    required this.expensesTotalCop,
    required this.netTotalCop,
  });

  final int salesTotalCop;
  final int expensesTotalCop;
  final int netTotalCop;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(
          label: 'Ventas',
          amount: salesTotalCop.toCOP,
          color: AppDesignColors.success,
        ),
        const SizedBox(width: 12),
        _StatChip(
          label: 'Gastos',
          amount: expensesTotalCop.toCOP,
          color: AppDesignColors.error,
        ),
        const SizedBox(width: 12),
        _StatChip(
          label: 'Neto',
          amount: netTotalCop.toCOP,
          color: AppDesignColors.onSurface,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppDesignColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppDesignColors.divider),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: AppDesignTextStyles.boldInter14(color),
            ),
          ],
        ),
      ),
    );
  }
}
