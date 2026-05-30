import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Deuda inexistente o no cargada.
class DebtDetailNotFoundView extends StatelessWidget {
  const DebtDetailNotFoundView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 48, color: AppDesignColors.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              'Deuda no encontrada.',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.semiboldInter16(
                AppDesignColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
