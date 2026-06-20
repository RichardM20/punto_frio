import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Tarjeta de lectura de la caja mayor en el formulario de apertura.
class OpenShiftMainCashCard extends StatelessWidget {
  const OpenShiftMainCashCard({super.key, required this.main});

  final FinancialAccountModel main;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                main.name,
                style: AppDesignTextStyles.semiboldInter15(
                  AppDesignColors.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryExtraLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'CAJA MAYOR',
                  style: AppDesignTextStyles.semiboldInter11(
                    AppDesignColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Saldo disponible: ${main.currentBalance.toCOP}',
            style: AppDesignTextStyles.boldInter16(AppDesignColors.onSuccess),
          ),
          const SizedBox(height: 4),
          Text(
            'El fondo de apertura sale de aquí; el resto permanece en caja mayor.',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
