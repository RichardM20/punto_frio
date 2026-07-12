import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Card de cuenta bancaria operativa del turno abierto.
class CashShiftOpenBankAccountCard extends StatelessWidget {
  const CashShiftOpenBankAccountCard({
    super.key,
    required this.bankAccountName,
    required this.openingBalanceCop,
    this.expectedClosingCop,
  });

  final String bankAccountName;
  final int openingBalanceCop;
  final int? expectedClosingCop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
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
          Row(
            children: [
              Text(
                'CUENTA BANCO DEL TURNO',
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceVariant,
                ).copyWith(letterSpacing: 0.5),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  bankAccountName,
                  style: AppDesignTextStyles.semiboldInter11(
                    AppDesignColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Saldo de apertura (app bancaria)',
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            openingBalanceCop.toCOP,
            style: AppDesignTextStyles.extraBoldManrope22(
              AppDesignColors.onSurface,
            ),
          ),
          if (expectedClosingCop != null) ...[
            const SizedBox(height: 12),
            Text(
              'Esperado al cierre (según movimientos)',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              expectedClosingCop!.toCOP,
              style: AppDesignTextStyles.semiboldInter16(
                AppDesignColors.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
