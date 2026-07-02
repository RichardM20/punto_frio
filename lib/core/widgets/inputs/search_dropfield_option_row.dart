import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Botón circular de acción en filas del panel de [SearchAutocompleteDropfield].
class SearchDropfieldCircleAction extends StatelessWidget {
  const SearchDropfieldCircleAction({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppDesignColors.primary,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 20,
            color: AppDesignColors.onPrimary,
          ),
        ),
      ),
    );

    if (tooltip == null || tooltip!.isEmpty) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Fila estándar del panel desplegable de [SearchAutocompleteDropfield].
class SearchDropfieldOptionRow extends StatelessWidget {
  const SearchDropfieldOptionRow({
    super.key,
    required this.title,
    required this.onSelect,
    this.subtitle,
    this.leading,
    this.actionIcon = Icons.check_rounded,
    this.actionTooltip,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final IconData actionIcon;
  final String? actionTooltip;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle?.trim() ?? '';

    return InkWell(
      onTap: onSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTextStyles.boldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            SearchDropfieldCircleAction(
              icon: actionIcon,
              tooltip: actionTooltip,
              onPressed: onSelect,
            ),
          ],
        ),
      ),
    );
  }
}
