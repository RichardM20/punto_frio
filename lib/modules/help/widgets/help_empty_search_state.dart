import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Mensaje cuando la búsqueda de ayuda no devuelve resultados.
class HelpEmptySearchState extends StatelessWidget {
  const HelpEmptySearchState({
    super.key,
    required this.query,
    required this.onSuggestionTap,
  });

  final String query;
  final ValueChanged<String> onSuggestionTap;

  static const List<String> _suggestions = [
    'Deudores',
    'Ventas',
    'Cuentas',
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(
              'No encontramos ayuda para «$query».',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface,
              ),
            ),
            Text(
              'Prueba con:',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _suggestions)
                  ActionChip(
                    label: Text(s),
                    onPressed: () => onSuggestionTap(s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
