import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Placeholder hasta Fase 2 del módulo de cierre de caja (turnos y arqueo).
class CashShiftPlaceholderPage extends StatelessWidget {
  const CashShiftPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      title: 'Cierre de caja',
      bodyMobile: _CashShiftPlaceholderBody(),
      bodyWeb: _CashShiftPlaceholderBody(isWeb: true),
    );
  }
}

class _CashShiftPlaceholderBody extends StatelessWidget {
  const _CashShiftPlaceholderBody({this.isWeb = false});

  final bool isWeb;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWeb) ...[
            Text(
              'Cierre de caja',
              style: AppDesignTextStyles.semiboldInter20(),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            color: AppDesignColors.primaryExtraLight,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    'Próximamente',
                    style: AppDesignTextStyles.boldInter16(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                  Text(
                    'Aquí podrás abrir y cerrar turno, hacer arqueo y generar '
                    'el Reporte Z. Por ahora configura la caja mayor en tus cuentas.',
                    style: AppDesignTextStyles.regularInter14(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
