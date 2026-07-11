import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/utils/inventory_period_metric_definitions.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/summary/inventory_period_differences_section.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/summary/inventory_period_metric_tile.dart';

/// Grid de KPIs del resumen de arqueo cerrado.
class InventoryPeriodSummaryContent extends StatelessWidget {
  const InventoryPeriodSummaryContent({
    super.key,
    required this.props,
    this.compact = true,
  });

  final InventoryPeriodBodyProps props;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final snapshot = props.activeSnapshot;
    if (snapshot == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final values = inventoryPeriodMetricValuesFromSnapshot(snapshot);
    final anomalies = snapshot.anomalyLines;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Resumen del arqueo',
                style: AppDesignTextStyles.semiboldInter18(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
            OutlinedPrimaryButton(
              label: 'Volver',
              icon: Icons.arrow_back,
              fullWidth: false,
              onPressed: props.onBackFromSummary,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (anomalies.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppDesignColors.warningSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${anomalies.length} producto(s) con más stock físico que el '
              'registrado en la app (sobrante). Revisa el detalle.',
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: compact ? 2 : 4,
            mainAxisExtent: compact ? 168 : 172,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: values.length,
          itemBuilder: (context, index) {
            final value = values[index];
            final def = kInventoryPeriodMetricDefs[value.id]!;
            return InventoryPeriodMetricTile(
              def: def,
              value: value,
              compact: compact,
            );
          },
        ),
        const SizedBox(height: 20),
        InventoryPeriodDifferencesSection(
          lines: snapshot.lines,
          compact: compact,
        ),
      ],
    );
  }
}
