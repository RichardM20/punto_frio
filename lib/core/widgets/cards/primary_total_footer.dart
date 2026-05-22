import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Pie de resumen con fondo [AppDesignTokens.primary]: título, valor grande y etiqueta de unidad.
///
/// Usado en calculadora de stock y otros totales agregados en unidad base.
class PrimaryTotalFooter extends StatelessWidget {
  const PrimaryTotalFooter({
    super.key,
    required this.title,
    required this.total,
    required this.unitLabel,
    this.unitSuffix = 'BASE',
    this.leadingIcon = Icons.inventory_2_outlined,
    this.backgroundColor = AppDesignTokens.primary,
  });

  /// Título a la izquierda (p. ej. «Total Inventario Inicial»).
  final String title;

  /// Valor numérico destacado.
  final int total;

  /// Primera línea bajo el número (p. ej. «unidades base»).
  final String unitLabel;

  /// Segunda línea en mayúsculas (p. ej. «BASE»).
  final String unitSuffix;

  final IconData leadingIcon;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(leadingIcon, color: Colors.white, size: 28),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 6,
            children: [
              Text(
                '$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    unitLabel,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    unitSuffix,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
