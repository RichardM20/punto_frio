import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/actions/cash_shift_flow.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_closed/cash_shift_closed_history_empty.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/widgets/shift_closed/cash_shift_closed_shift_history_tile.dart';

/// Panel lateral de turnos cerrados recientemente (web turno abierto).
class CashShiftRecentClosedPanel extends StatelessWidget {
  const CashShiftRecentClosedPanel({
    super.key,
    required this.closedShifts,
    this.maxItems = 5,
  });

  final List<CashShiftModel> closedShifts;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final items = closedShifts.take(maxItems).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppDesignColors.onSurface04,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Turnos cerrados recientemente',
            style: AppDesignTextStyles.semiboldInter16(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const CashShiftClosedHistoryEmpty(compact: true)
          else
            ...items.map(
              (shift) => CashShiftClosedShiftHistoryTile(
                shift: shift,
                compact: true,
                onTap: () => openClosedShiftReportFlow(shift),
              ),
            ),
        ],
      ),
    );
  }
}
