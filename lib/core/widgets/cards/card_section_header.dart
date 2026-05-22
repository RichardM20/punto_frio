import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Encabezado de sección en tarjetas de formulario: icono, título y divisor.
class CardSectionHeader extends StatelessWidget {
  const CardSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;

  /// Acción opcional a la derecha del título (p. ej. botón «AÑADIR»).
  final Widget? trailing;

  /// Si es falso, solo muestra la fila icono + título (sin espaciado inferior).
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 10,
          children: [
            Icon(icon, size: 22, color: AppDesignTokens.primary),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppDesignTokens.primary,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (showDivider) ...[
          const SizedBox(height: 14),
          Divider(color: Colors.grey.shade200, height: 1),
        ],
      ],
    );
  }
}
