import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Encabezado del sheet: título, subtítulo y cerrar.
class AddPresentationSheetHeader extends StatelessWidget {
  const AddPresentationSheetHeader({
    super.key,
    required this.onClose,
    this.title = 'Agregar Presentación',
    this.subtitle = 'Configure una nueva unidad para las ventas del producto',
  });

  final VoidCallback onClose;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppDesignTextStyles.boldInter20(AppDesignColors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppDesignTextStyles.regularInter13().copyWith(height: 1.3),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: Icon(Icons.close, color: AppDesignColors.onSurfaceMuted),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
