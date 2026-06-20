import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Saldo de la caja mayor disponible para abrir un nuevo turno (mobile y web).
class CashShiftMainAccountBalanceCard extends StatelessWidget {
  const CashShiftMainAccountBalanceCard({
    super.key,
    required this.balanceCop,
  });

  final int balanceCop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Row(
        spacing: 4,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Caja Mayor',
                  style: AppDesignTextStyles.semiboldInter12(
                    AppDesignColors.primaryDark,
                  ),
                ),
                Text(
                  'Base disponible para nuevos turnos',
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            balanceCop.toCOP,
            style: AppDesignTextStyles.extraBoldManrope22(
              AppDesignColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
