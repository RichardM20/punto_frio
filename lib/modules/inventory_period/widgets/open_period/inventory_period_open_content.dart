import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/shared/inventory_period_body_props.dart';

/// Vista con periodo abierto: preview de compras y CTA cerrar.
class InventoryPeriodOpenContent extends StatelessWidget {
  const InventoryPeriodOpenContent({super.key, required this.props});

  final InventoryPeriodBodyProps props;

  @override
  Widget build(BuildContext context) {
    final opened = props.openPeriod?.openedAt;
    final openedLabel =
        opened != null ? formatShortDateTime(opened) : 'Fecha de apertura';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppDesignColors.primarySurface.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppDesignColors.primary.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Arqueo en curso',
                style: AppDesignTextStyles.semiboldInter18(
                  AppDesignColors.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Abierto: $openedLabel',
                style: AppDesignTextStyles.regularInter13(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Compras en el periodo: ${props.purchaseCountPreview} '
                '(${props.purchasesCostPreviewCop.toCOP})',
                style: AppDesignTextStyles.semiboldInter13(
                  AppDesignColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Cerrar arqueo',
                icon: Icons.check_circle_outline,
                onPressed: props.submitting ? null : props.onStartClose,
                isLoading: props.submitting,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Registra las compras en la app con normalidad. Al cerrar, ingresa '
          'el conteo físico final por producto.',
          style: AppDesignTextStyles.regularInter13(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
