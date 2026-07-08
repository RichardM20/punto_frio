import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/utils/week_summary_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_reparto_card_web.dart';

/// Fila o columna de tarjetas grandes de reparto sugerido (vista web).
class WeekSummaryWebRepartoSection extends StatelessWidget {
  const WeekSummaryWebRepartoSection({
    super.key,
    required this.valuesById,
  });

  final Map<WeekSummaryMetricId, WeekSummaryMetricValue> valuesById;

  @override
  Widget build(BuildContext context) {
    final gananciaCard = WeekSummaryRepartoCardWeb(
      metricId: WeekSummaryMetricId.gananciaDueno,
      value: valuesById[WeekSummaryMetricId.gananciaDueno]!,
      badgeLabel: '$kWeekSummaryOwnerSharePercent % asignado',
      icon: Icons.payments_outlined,
      iconBg: AppDesignColors.secondary,
      amountColor: AppDesignColors.secondary,
    );
    final inversionCard = WeekSummaryRepartoCardWeb(
      metricId: WeekSummaryMetricId.inversion,
      value: valuesById[WeekSummaryMetricId.inversion]!,
      badgeLabel: '$kWeekSummaryReinversionSharePercent % sugerido',
      icon: Icons.trending_up,
      iconBg: AppDesignColors.primary,
      amountColor: AppDesignColors.primary,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 640) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Expanded(child: gananciaCard),
              Expanded(child: inversionCard),
            ],
          );
        }

        return Column(
          spacing: 16,
          children: [gananciaCard, inversionCard],
        );
      },
    );
  }
}
