import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/shared/week_summary_body_props.dart';
import 'package:punto_frio_donde_angel/modules/week_summary/widgets/web/week_summary_web_content.dart';

/// Cuerpo web del resumen «Semana a semana» (layout Stitch).
class WeekSummaryBodyWeb extends StatelessWidget {
  const WeekSummaryBodyWeb({super.key, required this.props});

  final WeekSummaryBodyProps props;

  @override
  Widget build(BuildContext context) {
    if (props.loading && props.snapshot == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final hPad = LayoutService.weekSummaryWebHorizontalPadding(
          constraints.maxWidth,
        );
        return RefreshIndicator(
          onRefresh: props.onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 48),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LayoutService.maxContentWidth,
                ),
                child: WeekSummaryWebContent(props: props),
              ),
            ),
          ),
        );
      },
    );
  }
}
