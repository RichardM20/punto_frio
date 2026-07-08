import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_header.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_reload_bar.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_snapshot_content.dart';

/// Columna principal del cuerpo web (cabecera + recarga + KPIs).
class WeekSummaryWebContent extends StatelessWidget {
  const WeekSummaryWebContent({super.key, required this.props});

  final WeekSummaryBodyProps props;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        WeekSummaryWebHeader(
          onPeriodChanged: props.onPeriodChanged,
          onPeriodGranularityChanged: props.onPeriodGranularityChanged,
        ),
        if (props.loading && props.snapshot != null) const WeekSummaryReloadBar(),
        WeekSummaryWebSnapshotContent(props: props),
      ],
    );
  }
}
