import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class CashShiftEmptyScreen extends StatelessWidget {
  const CashShiftEmptyScreen({super.key, this.onGoToAccounts});

  final VoidCallback? onGoToAccounts;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono circular
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppDesignColors.primaryExtraLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_outlined,
                size: 40,
                color: AppDesignColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            // Título
            Text(
              'Configura una caja mayor',
              style: AppDesignTextStyles.semiboldInter20(
                AppDesignColors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            // Descripción
            Text(
              'Para abrir turnos de caja, designa una cuenta de efectivo como caja mayor en el panel de cuentas.',
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Botón "Ir a cuentas →"
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                onPressed: onGoToAccounts,
                label: 'Ir a cuentas',
                icon: Icons.arrow_forward,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
