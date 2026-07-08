import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Cabecera interior de la vista web (eyebrow + título + selector de periodo).
class WeekSummaryWebHeader extends StatelessWidget {
  const WeekSummaryWebHeader({
    super.key,
    required this.onPeriodChanged,
    required this.onPeriodGranularityChanged,
  });

  final void Function(DateTimeRange range) onPeriodChanged;
  final void Function(PeriodFilter filter) onPeriodGranularityChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 640;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const _TitleBlock(),
              PeriodSelector(
                onPeriodChanged: onPeriodChanged,
                onPeriodGranularityChanged: onPeriodGranularityChanged,
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(child: _TitleBlock()),
            const SizedBox(width: 16),
            Flexible(
              child: PeriodSelector(
                onPeriodChanged: onPeriodChanged,
                onPeriodGranularityChanged: onPeriodGranularityChanged,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          'RESUMEN DE OPERACIÓN',
          style: AppDesignTextStyles.semiboldInter12(
            AppDesignColors.onSurfaceMuted,
          ),
        ),
        Text(
          'Semana a semana',
          style: AppDesignTextStyles.extraBoldManrope28(
            AppDesignColors.onSurface,
          ),
        ),
      ],
    );
  }
}
