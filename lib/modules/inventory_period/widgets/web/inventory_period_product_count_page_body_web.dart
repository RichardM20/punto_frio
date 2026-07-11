import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/widgets/open_period/inventory_period_product_count_form_body.dart';

/// Cuerpo de la pantalla de conteo optimizado para escritorio ancho.
class InventoryPeriodProductCountPageBodyWeb extends StatelessWidget {
  const InventoryPeriodProductCountPageBodyWeb({
    super.key,
    required this.subtitle,
    required this.confirmLabel,
    required this.filledCount,
    required this.totalCount,
    required this.isSubmitting,
    required this.formBody,
    required this.onSubmit,
    required this.onClose,
  });

  final String subtitle;
  final String confirmLabel;
  final int filledCount;
  final int totalCount;
  final bool isSubmitting;
  final Widget formBody;
  final Future<void> Function() onSubmit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: constraints.maxHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subtitle,
                          style: AppDesignTextStyles.regularInter14(
                            AppDesignColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        InventoryPeriodCountSummaryChip(
                          filled: filledCount,
                          total: totalCount,
                          stretch: false,
                        ),
                      ],
                    ),
                  ),
                  DialogActionButtonRow(
                    secondaryLabel: 'Cancelar',
                    primaryLabel: confirmLabel,
                    onSecondary: onClose,
                    onPrimary: isSubmitting ? null : onSubmit,
                    isLoading: isSubmitting,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(child: formBody),
            ],
          ),
        );
      },
    );
  }
}
