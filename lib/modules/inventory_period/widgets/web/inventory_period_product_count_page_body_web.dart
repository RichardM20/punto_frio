import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Cuerpo de la pantalla de conteo optimizado para escritorio ancho.
///
/// La tabla ocupa el lado izquierdo y un panel lateral fijo agrupa el resumen,
/// el descuento del periodo y las acciones (guardar / cancelar).
class InventoryPeriodProductCountPageBodyWeb extends StatelessWidget {
  const InventoryPeriodProductCountPageBodyWeb({
    super.key,
    required this.confirmLabel,
    required this.discountController,
    required this.filledCount,
    required this.totalCount,
    required this.isSubmitting,
    required this.formBody,
    required this.onSubmit,
    required this.onClose,
  });

  final String confirmLabel;
  final TextEditingController discountController;
  final int filledCount;
  final int totalCount;
  final bool isSubmitting;
  final Widget formBody;
  final Future<void> Function() onSubmit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 30,
        children: [
          Flexible(flex: 1, child: formBody),
          Flexible(
            flex: 1,
            child: SizedBox(
                width: 320,
                child: _SidePanel(
                  confirmLabel: confirmLabel,
                discountController: discountController,
                filledCount: filledCount,
                totalCount: totalCount,
                isSubmitting: isSubmitting,
                onSubmit: onSubmit,
                onClose: onClose,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.confirmLabel,
    required this.discountController,
    required this.filledCount,
    required this.totalCount,
    required this.isSubmitting,
    required this.onSubmit,
    required this.onClose,
  });

  final String confirmLabel;
  final TextEditingController discountController;
  final int filledCount;
  final int totalCount;
  final bool isSubmitting;
  final Future<void> Function() onSubmit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppDesignColors.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 16,
        children: [
          Column(
            spacing: 12,
            children: [
              Text(
                'Puedes ingresar un descuento para el periodo actual. Esto se aplicará a tus utilidades.',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              PriceInputField(
                labelText: 'Descuento del periodo (COP)',
                controller: discountController,
                showCurrencyPrefix: false,
              ),
            ],
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              PrimaryButton(
                label: confirmLabel,
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : onSubmit,
              ),
              const SizedBox(height: 4),
              CancelTextButton(
                expand: true,
                onPressed: isSubmitting ? null : onClose,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
