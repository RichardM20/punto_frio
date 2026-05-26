import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Encabezado de sección en detalle de proveedor (alineado al detalle de fiado).
class SupplierDetailSectionHeading extends StatelessWidget {
  const SupplierDetailSectionHeading({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppDesignColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppDesignColors.onSurface,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
