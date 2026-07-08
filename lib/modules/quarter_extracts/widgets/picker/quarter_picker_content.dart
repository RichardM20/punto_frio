import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/quarter_extracts/controllers/quarter_extracts_controller.dart';

enum QuarterExtractKind { sales, purchases }

/// Lista scrolleable de trimestres calendario disponibles.
class QuarterPickerContent extends StatelessWidget {
  const QuarterPickerContent({
    super.key,
    required this.kind,
    required this.quarters,
    required this.isExporting,
    required this.onQuarterSelected,
  });

  final QuarterExtractKind kind;
  final List<QuarterPeriod> quarters;
  final bool isExporting;
  final ValueChanged<QuarterPeriod> onQuarterSelected;

  @override
  Widget build(BuildContext context) {
    if (quarters.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No hay trimestres disponibles.',
          style: AppDesignTextStyles.regularInter14(
            AppDesignColors.onSurfaceMuted,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Selecciona el trimestre',
            style: AppDesignTextStyles.regularInter16(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: quarters.length,
          separatorBuilder: (_, _) => const SizedBox(height: 2),
          itemBuilder: (context, index) {
            final quarter = quarters[index];
            return Card(
              color: AppDesignColors.background,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: AppDesignColors.borderSubtle),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListTile(
                  enabled: !isExporting,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    quarterRangeLabel(quarter),
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  subtitle: Text(
                    quarterShortLabel(quarter),
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceMuted,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.picture_as_pdf_outlined,
                    color: AppDesignColors.primary,
                  ),
                  onTap: isExporting ? null : () => _onTap(quarter),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _onTap(QuarterPeriod quarter) {
    final controller = QuarterExtractsController.to;
    if (controller.isExporting.value || isExporting) return;
    onQuarterSelected(quarter);
    Future.microtask(() {
      switch (kind) {
        case QuarterExtractKind.sales:
          controller.exportSalesQuarter(quarter);
        case QuarterExtractKind.purchases:
          controller.exportPurchaseQuarter(quarter);
      }
    });
  }
}
