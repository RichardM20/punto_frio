import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/mobile/inventory_period_mobile_scroll_content.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';

/// Cuerpo mobile del arqueo de inventario.
class InventoryPeriodBodyMobile extends StatelessWidget {
  const InventoryPeriodBodyMobile({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: props.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 60),
        child: InventoryPeriodMobileScrollContent(props: props),
      ),
    );
  }
}
