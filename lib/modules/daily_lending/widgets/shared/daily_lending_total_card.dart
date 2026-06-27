import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Variante visual del KPI «Total por cobrar».
enum DailyLendingTotalCardVariant { mobile, web }

/// Tarjeta KPI «Total por cobrar» en listado de cobra diarios.
class DailyLendingTotalCard extends StatelessWidget {
  const DailyLendingTotalCard({
    super.key,
    required this.totalCop,
    this.variant = DailyLendingTotalCardVariant.mobile,
    this.subtitle,
  });

  final int totalCop;
  final DailyLendingTotalCardVariant variant;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final isWeb = variant == DailyLendingTotalCardVariant.web;
    final amountStyle = isWeb
        ? AppDesignTextStyles.extraBoldManrope28(AppDesignColors.primary)
        : AppDesignTextStyles.extraBoldManrope28(AppDesignColors.onSuccess);

    return DailyLendingSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          if (isWeb)
            Positioned(
              top: 0,
              right: 0,
              child: Icon(
                Icons.payments_outlined,
                size: 40,
                color: AppDesignColors.primary.withValues(alpha: 0.12),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (!isWeb) ...[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppDesignColors.warningSurface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.savings_outlined,
                    color: AppDesignColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtitle ?? 'TOTAL POR COBRAR',
                      style: AppDesignTextStyles.semiboldInter11(
                        AppDesignColors.onSurfaceVariant,
                      ).copyWith(letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 4),
                    Text(totalCop.toCOP, style: amountStyle),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
