import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta hero con total cobrado y estado de pago.
class SaleDetailTotalHeroCard extends StatelessWidget {
  const SaleDetailTotalHeroCard({super.key, required this.sale});

  final SaleModel sale;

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
            color: Colors.black.withValues(alpha: 0.06),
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
                  'TOTAL COBRADO',
                  style: AppDesignTextStyles.semiboldInter12(
                    AppDesignColors.onPrimary.withValues(alpha: 0.85),
                  ).copyWith(letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  sale.totalFinal.toCOP,
                  style: AppDesignTextStyles.extraBoldManrope28(
                    AppDesignColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: _PaymentStatusChip(sale: sale),
          ),
          if (sale.discountAmount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                'Descuento aplicado: -${sale.discountAmount.toCOP}',
                style: AppDesignTextStyles.semiboldInter12(
                  AppDesignColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PaymentStatusChip extends StatelessWidget {
  const _PaymentStatusChip({required this.sale});

  final SaleModel sale;

  @override
  Widget build(BuildContext context) {
    final hasAnomaly = sale.hasAnomalousPaymentSplits;
    final label = hasAnomaly ? 'REVISAR TRAMOS' : 'PAGO COMPLETADO';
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
          style: AppDesignTextStyles.boldInter12(fgColor)
              .copyWith(letterSpacing: 0.5),
        ),
      ),
    );
  }
}
