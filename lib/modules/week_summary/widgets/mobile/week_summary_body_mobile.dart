import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/mobile/week_summary_mobile_content.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';

/// Cuerpo mobile del resumen «Semana a semana» (grid 2 columnas).
class WeekSummaryBodyMobile extends StatelessWidget {
  const WeekSummaryBodyMobile({super.key, required this.props});

  final WeekSummaryBodyProps props;

  @override
  Widget build(BuildContext context) {
    return WeekSummaryMobileContent(props: props);
  }
}
