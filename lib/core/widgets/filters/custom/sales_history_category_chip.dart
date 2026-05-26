import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Chip de categoría en el sheet de filtros del historial de ventas.
class SalesHistoryCategoryChip extends StatelessWidget {
  const SalesHistoryCategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.accent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = selected
        ? AppDesignColors.primary
        : accent
        ? cs.primaryContainer.withValues(alpha: 0.35)
        : Colors.grey.shade100;
    final fg = selected
        ? Colors.white
        : accent
        ? AppDesignColors.primary
        : AppDesignColors.onSurface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: selected
                  ? AppDesignColors.primary
                  : accent
                  ? AppDesignColors.primary.withValues(alpha: 0.4)
                  : Colors.grey.shade300,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
