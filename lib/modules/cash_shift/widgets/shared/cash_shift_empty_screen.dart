import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Empty state cuando no hay cuenta marcada como caja mayor (Stitch MOBILE/WEB-04).
class CashShiftEmptyScreen extends StatelessWidget {
  const CashShiftEmptyScreen({super.key, this.onGoToAccounts});

  final VoidCallback? onGoToAccounts;

  static const _contentMaxWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppDesignColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minHeight = constraints.maxHeight.isFinite && constraints.maxHeight > 0
              ? constraints.maxHeight
              : MediaQuery.sizeOf(context).height * 0.75;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _contentMaxWidth,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppDesignColors.primaryExtraLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 32,
                            color: AppDesignColors.primary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Configura una caja mayor',
                          style: AppDesignTextStyles.semiboldInter20(
                            AppDesignColors.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Para abrir turnos de caja, designa una cuenta de '
                          'efectivo como caja mayor en el panel de cuentas.',
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        PrimaryButton(
                          onPressed: onGoToAccounts,
                          label: 'Ir a cuentas',
                          icon: Icons.arrow_forward,
                          height: 48,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
