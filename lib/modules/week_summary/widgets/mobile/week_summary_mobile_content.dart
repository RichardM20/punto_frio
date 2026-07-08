import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/mobile/week_summary_mobile_scroll_content.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_reload_bar.dart';

/// Columna principal del cuerpo mobile (selector + recarga + scroll).
class WeekSummaryMobileContent extends StatelessWidget {
  const WeekSummaryMobileContent({super.key, required this.props});

  final WeekSummaryBodyProps props;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeriodSelector(
          onPeriodChanged: props.onPeriodChanged,
          onPeriodGranularityChanged: props.onPeriodGranularityChanged,
        ),
        const SizedBox(height: 12),
        if (props.loading && props.snapshot != null)
          const Padding(
            padding: EdgeInsets.only(top: 8, bottom: 4),
            child: WeekSummaryReloadBar(),
          ),
        Expanded(child: WeekSummaryMobileScrollContent(props: props)),
      ],
    );
  }
}
