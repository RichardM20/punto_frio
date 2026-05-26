import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class PresentationTileCard extends StatelessWidget {
  const PresentationTileCard.square({
    super.key,
    required this.selected,
    required this.icon,
    required this.title,
    required this.priceLine,
    required this.onTap,
  }) : _square = true;

  const PresentationTileCard.listRow({
    super.key,
    required this.selected,
    required this.icon,
    required this.title,
    required this.priceLine,
    required this.onTap,
  }) : _square = false;

  final bool _square;
  final bool selected;
  final IconData icon;
  final String title;
  final String priceLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = Border.all(
      color: selected
          ? AppDesignColors.primary
          : AppDesignColors.outline.withValues(alpha: 0.35),
      width: selected ? 2 : 1,
    );
    final fill = selected
        ? AppDesignColors.primary.withValues(alpha: 0.08)
        : AppDesignColors.surface;

    if (_square) {
      return Material(
        color: fill,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 148,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: border,
            ),
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (selected)
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: AppDesignColors.primary,
                      size: 22,
                    ),
                  ),
                Align(
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 36, color: AppDesignColors.primary),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppDesignColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        priceLine,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppDesignColors.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: border,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Stack(
            children: [
              if (selected)
                const Positioned(
                  top: 0,
                  right: 36,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: AppDesignColors.primary,
                    size: 22,
                  ),
                ),
              Row(
                children: [
                  Icon(icon, size: 28, color: AppDesignColors.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppDesignColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          priceLine,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppDesignColors.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppDesignColors.onSurface.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
