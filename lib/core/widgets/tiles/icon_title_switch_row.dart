import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Fila con icono circular, título, subtítulo y [Switch] (opciones / atributos).
///
/// Usado en tarjetas de configuración (p. ej. variación frío / clima del producto).
class IconTitleSwitchRow extends StatelessWidget {
  const IconTitleSwitchRow({
    super.key,
    required this.leadingIcon,
    required this.iconColor,
    required this.iconCircleColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData leadingIcon;
  final Color iconColor;
  final Color iconCircleColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconCircleColor,
              shape: BoxShape.circle,
            ),
            child: Icon(leadingIcon, size: 22, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppDesignTextStyles.semiboldInter16(
                    AppDesignColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppDesignTextStyles.regularInter13(
                    AppDesignColors.onSurfaceVariant,
                  ).copyWith(height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppDesignColors.primary;
              }
              return AppDesignColors.divider;
            }),
            thumbColor: WidgetStateProperty.all(AppDesignColors.onPrimary),
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}
