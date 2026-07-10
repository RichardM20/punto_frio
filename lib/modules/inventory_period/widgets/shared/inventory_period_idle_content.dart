import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_history_empty.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_history_tile.dart';

/// Vista sin periodo abierto: iniciar arqueo + historial.
class InventoryPeriodIdleContent extends StatelessWidget {
  const InventoryPeriodIdleContent({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppDesignColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppDesignColors.outlineVariant),
          ),
          child: Column(
            children: [
              Icon(
                Icons.fact_check_outlined,
                size: 40,
                color: AppDesignColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Sin arqueo abierto',
                style: AppDesignTextStyles.semiboldInter18(
                  AppDesignColors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                props.lastClosedLabel ??
                    'Inicia un arqueo para registrar el inventario inicial '
                        'y compararlo al cierre.',
                textAlign: TextAlign.center,
                style: AppDesignTextStyles.regularInter13(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Iniciar arqueo',
                icon: Icons.play_arrow_outlined,
                onPressed: props.submitting ? null : props.onStartOpen,
                isLoading: props.submitting,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Historial de arqueos',
          style: AppDesignTextStyles.semiboldInter14(AppDesignColors.onSurface),
        ),
        const SizedBox(height: 8),
        if (props.closedPeriods.isEmpty)
          const InventoryPeriodHistoryEmpty()
        else
          ...props.closedPeriods.map(
            (p) => InventoryPeriodHistoryTile(
              period: p,
              onTap: () => props.onViewClosed(p.id),
            ),
          ),
      ],
    );
  }
}
