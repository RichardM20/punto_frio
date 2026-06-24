import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/widgets/shared/daily_lending_surface_card.dart';

/// Estado vacío del historial de préstamos de un deudor.
class BorrowerLoansEmptyState extends StatelessWidget {
  const BorrowerLoansEmptyState({
    super.key,
    this.compact = false,
    this.onCreateLoan,
  });

  final bool compact;
  final VoidCallback? onCreateLoan;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 32,
        vertical: compact ? 24 : 40,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 36,
              color: AppDesignColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Sin préstamos registrados',
            style: AppDesignTextStyles.semiboldInter18(
              AppDesignColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Crea el primer préstamo para este deudor y lleva el seguimiento '
            'de cuotas y abonos.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (!compact && onCreateLoan != null) ...[
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Nuevo préstamo',
              icon: Icons.add,
              height: 48,
              width: 220,
              onPressed: onCreateLoan,
            ),
          ],
        ],
      ),
    );

    if (compact) {
      return Center(child: content);
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: DailyLendingSurfaceCard(
        padding: EdgeInsets.zero,
        child: Center(child: content),
      ),
    );
  }
}
