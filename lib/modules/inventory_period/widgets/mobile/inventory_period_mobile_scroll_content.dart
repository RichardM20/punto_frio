import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_open_content.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_idle_content.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/summary/inventory_period_summary_content.dart';

/// Scroll principal mobile del arqueo de inventario.
class InventoryPeriodMobileScrollContent extends StatelessWidget {
  const InventoryPeriodMobileScrollContent({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    if (props.loading && props.activeSnapshot == null && props.openPeriod == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (props.activeSnapshot != null) {
      return InventoryPeriodSummaryContent(props: props, compact: true);
    }
    if (props.openPeriod != null) {
      return InventoryPeriodOpenContent(props: props);
    }
    return InventoryPeriodIdleContent(props: props);
  }
}
