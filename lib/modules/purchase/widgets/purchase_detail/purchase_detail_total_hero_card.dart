import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta hero con total de compra y estado de pago.
class PurchaseDetailTotalHeroCard extends StatelessWidget {
  const PurchaseDetailTotalHeroCard({super.key, required this.purchase});

  final PurchaseModel purchase;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 12,
            color: AppDesignColors.onSurface.withValues(alpha: 0.06),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: const BoxDecoration(
              color: AppDesignColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                Text(
                  'TOTAL DE LA COMPRA',
                  style: AppDesignTextStyles.semiboldInter12(
                    AppDesignColors.onPrimary.withValues(alpha: 0.85),
                  ).copyWith(letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  purchase.totalCost.toCOP,
                  style: AppDesignTextStyles.extraBoldManrope28(
                    AppDesignColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: _PurchaseStatusChip(purchase: purchase),
          ),
        ],
      ),
    );
  }
}

class _PurchaseStatusChip extends StatelessWidget {
  const _PurchaseStatusChip({required this.purchase});

  final PurchaseModel purchase;

  @override
  Widget build(BuildContext context) {
    final hasAnomaly = purchase.hasAnomalousPaymentSplits;
    final label = hasAnomaly ? 'REVISAR TRAMOS' : 'COMPRA REGISTRADA';
    final bgColor = hasAnomaly
        ? AppDesignColors.warningSurface
        : AppDesignColors.successSurface;
    final fgColor =
        hasAnomaly ? AppDesignColors.onWarning : AppDesignColors.onSuccess;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fgColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Text(
          label,
          style: AppDesignTextStyles.boldInter12(fgColor).copyWith(
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
