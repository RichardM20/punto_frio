import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_web_content.dart';

/// Cuerpo web del arqueo de inventario.
class InventoryPeriodBodyWeb extends StatelessWidget {
  const InventoryPeriodBodyWeb({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    if (props.loading &&
        props.activeSnapshot == null &&
        props.openPeriod == null) {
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
                child: InventoryPeriodWebContent(props: props),
              ),
            ),
          ),
        );
      },
    );
  }
}
