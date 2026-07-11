import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_model.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_history_empty.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_history_tile.dart';

/// Vista web sin periodo abierto: panel de inicio + historial en dos columnas.
class InventoryPeriodIdleContentWeb extends StatelessWidget {
  const InventoryPeriodIdleContentWeb({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    final historyItems = props.closedPeriods.take(12).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 840;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              _StartPanel(props: props),
              _HistoryPanel(
                items: historyItems,
                onTap: props.onViewClosed,
              ),
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              Expanded(child: _StartPanel(props: props)),
              Expanded(
                child: _HistoryPanel(
                  items: historyItems,
                  onTap: props.onViewClosed,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StartPanel extends StatelessWidget {
  const _StartPanel({required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppDesignColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppDesignColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppDesignColors.primaryExtraLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.fact_check_outlined,
              size: 36,
              color: AppDesignColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Arqueo de inventario',
            style: AppDesignTextStyles.semiboldInter20(
              AppDesignColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            props.lastClosedLabel ??
                'Cuenta tu inventario físico y compáralo con lo que la app '
                    'tiene. El stock se actualiza a tu conteo.',
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          if (props.lastClosedLabel != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppDesignColors.primaryExtraLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                spacing: 4,
                children: [
                  Text(
                    'ÚLTIMO CIERRE',
                    style: AppDesignTextStyles.semiboldInter11(
                      AppDesignColors.primaryDark,
                    ),
                  ),
                  Text(
                    props.lastClosedLabel!,
                    style: AppDesignTextStyles.semiboldInter13(
                      AppDesignColors.primaryDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          if (props.lastClosedLabel != null) const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: PrimaryButton(
              label: 'Hacer arqueo',
              icon: Icons.fact_check_outlined,
              onPressed: props.submitting ? null : props.onStartOpen,
              isLoading: props.submitting,
              height: 48,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({
    required this.items,
    required this.onTap,
  });

  final List<InventoryPeriodModel> items;
  final void Function(String periodId) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppDesignColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: AppDesignColors.onSurface.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Historial de arqueos',
            style: AppDesignTextStyles.semiboldInter16(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Toca un cierre para ver el resumen de ese periodo.',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: InventoryPeriodHistoryEmpty(compact: true),
              ),
            )
          else
            ...items.map(
              (p) => InventoryPeriodHistoryTile(
                period: p,
                onTap: () => onTap(p.id),
                compact: true,
              ),
            ),
        ],
      ),
    );
  }
}
