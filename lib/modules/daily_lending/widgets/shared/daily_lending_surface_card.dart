import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Card blanca con borde del módulo cobra diarios (Stitch).
class DailyLendingSurfaceCard extends StatelessWidget {
  const DailyLendingSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.title,
    this.titleTrailing,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? title;
  final Widget? titleTrailing;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: AppDesignColors.surface,
      elevation: 1,
      shadowColor: AppDesignColors.onSurface.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppDesignColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: AppDesignTextStyles.semiboldInter16(),
                    ),
                  ),
                  ?titleTrailing,
                ],
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
    if (margin == null) return card;
    return Padding(padding: margin!, child: card);
  }
}
