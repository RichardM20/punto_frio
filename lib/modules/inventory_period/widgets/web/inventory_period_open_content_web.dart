import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';

/// Vista web con periodo abierto: estado + guía de pasos en dos columnas.
class InventoryPeriodOpenContentWeb extends StatelessWidget {
  const InventoryPeriodOpenContentWeb({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    final opened = props.openPeriod?.openedAt;
    final openedLabel =
        opened != null ? formatShortDateTime(opened) : 'Fecha de apertura';

    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 840;
        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 20,
            children: [
              _StatusPanel(
                openedLabel: openedLabel,
                props: props,
              ),
              const _StepsPanel(),
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              Expanded(
                flex: 5,
                child: _StatusPanel(
                  openedLabel: openedLabel,
                  props: props,
                ),
              ),
              const Expanded(
                flex: 4,
                child: _StepsPanel(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.openedLabel,
    required this.props,
  });

  final String openedLabel;
  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppDesignColors.primarySurface.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppDesignColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppDesignColors.primaryExtraLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.timelapse_outlined,
                  color: AppDesignColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arqueo en curso',
                      style: AppDesignTextStyles.semiboldInter20(
                        AppDesignColors.primaryDark,
                      ),
                    ),
                    Text(
                      'Abierto: $openedLabel',
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _MetricRow(
            label: 'Compras registradas',
            value: '${props.purchaseCountPreview}',
          ),
          const SizedBox(height: 8),
          _MetricRow(
            label: 'Costo de compras',
            value: props.purchasesCostPreviewCop.toCOP,
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: PrimaryButton(
              label: 'Cerrar arqueo',
              icon: Icons.check_circle_outline,
              onPressed: props.submitting ? null : props.onStartClose,
              isLoading: props.submitting,
              height: 48,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppDesignTextStyles.regularInter14(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: AppDesignTextStyles.semiboldInter15(
            AppDesignColors.onSurface,
          ),
        ),
      ],
    );
  }
}

class _StepsPanel extends StatelessWidget {
  const _StepsPanel();

  static const _steps = [
    (
      icon: Icons.inventory_2_outlined,
      title: 'Conteo inicial registrado',
      detail: 'El stock de apertura quedó guardado al iniciar el arqueo.',
    ),
    (
      icon: Icons.shopping_cart_outlined,
      title: 'Registra compras con normalidad',
      detail: 'Las compras del periodo se suman al cálculo de ventas inferidas.',
    ),
    (
      icon: Icons.fact_check_outlined,
      title: 'Cierra con conteo físico',
      detail:
          'Al cerrar, ingresa el stock final por producto y el descuento del periodo.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppDesignColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Pasos del arqueo',
            style: AppDesignTextStyles.semiboldInter16(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ..._steps.map(
            (step) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppDesignColors.primaryExtraLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      step.icon,
                      size: 20,
                      color: AppDesignColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: AppDesignTextStyles.semiboldInter14(
                            AppDesignColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.detail,
                          style: AppDesignTextStyles.regularInter13(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
