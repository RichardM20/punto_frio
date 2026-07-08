import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/mobile/week_summary_mobile_snapshot_content.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';

/// Scroll con pull-to-refresh y contenido de KPIs (vista mobile).
class WeekSummaryMobileScrollContent extends StatelessWidget {
  const WeekSummaryMobileScrollContent({super.key, required this.props});

  final WeekSummaryBodyProps props;

  @override
  Widget build(BuildContext context) {
    if (props.loading && props.snapshot == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: props.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 60),
        child: WeekSummaryMobileSnapshotContent(props: props),
      ),
    );
  }
}
