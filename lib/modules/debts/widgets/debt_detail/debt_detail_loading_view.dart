import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Estado de carga del detalle de deuda.
class DebtDetailLoadingView extends StatelessWidget {
  const DebtDetailLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppDesignColors.primary),
          const SizedBox(height: 16),
          Text(
            'Cargando…',
            style: AppDesignTextStyles.regularInter16(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
