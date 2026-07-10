import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/summary/inventory_period_summary_content.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_idle_content_web.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_open_content_web.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/web/inventory_period_web_header.dart';

/// Orquestador del contenido web del arqueo de inventario.
class InventoryPeriodWebContent extends StatelessWidget {
  const InventoryPeriodWebContent({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 28,
      children: [
        const InventoryPeriodWebHeader(),
        if (props.activeSnapshot != null)
          InventoryPeriodSummaryContent(props: props, compact: false)
        else if (props.openPeriod != null)
          InventoryPeriodOpenContentWeb(props: props)
        else
          InventoryPeriodIdleContentWeb(props: props),
      ],
    );
  }
}
