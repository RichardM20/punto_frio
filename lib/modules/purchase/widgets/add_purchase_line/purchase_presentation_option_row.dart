import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Fila seleccionable de presentación (compra configurable y legacy).
class PurchasePresentationOptionRow extends StatelessWidget {
  const PurchasePresentationOptionRow({
    super.key,
    required this.title,
    required this.factorHint,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String factorHint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppDesignColors.variationColdSurface
          : AppDesignColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppDesignColors.primary : AppDesignColors.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppDesignColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      factorHint,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  color: AppDesignColors.primary,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
