import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Chips horizontales de atajos de venta (top semanal o recientes de hoy).
class SalesShortcutChipsBar extends GetView<SalesController> {
  const SalesShortcutChipsBar({
    super.key,
    required this.title,
    required this.entries,
    this.topPadding = 12,
    this.isLastSellToday = false,
  });

  final String title;
  final List<SaleShortcutEntry> entries;
  final double topPadding;
  final bool isLastSellToday;
  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 0,
        children: [
          if (title.isNotEmpty)
            Text(
              title,
              style: AppDesignTextStyles.boldInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final entry in entries)
                  _SalesShortcutChip(
                    isLastSellToday: isLastSellToday,
                    labelName: entry.chipLabelName,
                    labelPresentation: entry.chipLabelPresentation,
                    labelTemperature: entry.chipLabelTemperature,
                    onTap: () => controller.openSaleLineForShortcut(entry),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesShortcutChip extends StatelessWidget {
  const _SalesShortcutChip({
    required this.labelName,
    required this.labelPresentation,
    required this.labelTemperature,
    required this.onTap,
    this.isLastSellToday = false,
  });

  final String? labelName;
  final String? labelPresentation;
  final String? labelTemperature;
  final VoidCallback onTap;
  final bool isLastSellToday;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppDesignColors.borderChip),
          color: AppDesignColors.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Text(
              '${labelName ?? ''} -',
              style: AppDesignTextStyles.semiboldInter12(
                AppDesignColors.onSurface,
              ),
            ),

            if (labelPresentation != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppDesignColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 4,
                  ),
                  child: Text(
                    labelPresentation ?? '',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ),
              ),

            if (labelTemperature != null && labelTemperature!.isNotEmpty) ...[
              Text(
                '-',
                style: AppDesignTextStyles.semiboldInter12(
                  AppDesignColors.onSurface,
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 4,
                  ),
                  child: Text(
                    labelTemperature ?? '',
                    style: AppDesignTextStyles.semiboldInter12(
                      AppDesignColors.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Placeholder mientras cargan atajos de venta.
class SalesShortcutChipsLoadingBar extends StatelessWidget {
  const SalesShortcutChipsLoadingBar({super.key, this.topPadding = 12});

  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Row(
        spacing: 8,
        children: List.generate(
          3,
          (_) => Container(
            width: 96,
            height: 32,
            decoration: BoxDecoration(
              color: AppDesignColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}
