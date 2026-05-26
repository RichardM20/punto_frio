import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Estado de carga del detalle de deuda.
class DebtDetailLoadingView extends StatelessWidget {
  const DebtDetailLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppDesignColors.primary),
          const SizedBox(height: 16),
          Text(
            'Cargando…',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
