import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Abre una hoja para capturar el **descuento del periodo** antes de guardar el
/// arqueo (uso en mobile). Devuelve el monto en COP, o `null` si se cancela.
Future<int?> openInventoryPeriodDiscountSheet({
  required String initialValue,
  required String confirmLabel,
}) {
  return Get.bottomSheet<int>(
    _InventoryPeriodDiscountSheet(
      initialValue: initialValue,
      confirmLabel: confirmLabel,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

class _InventoryPeriodDiscountSheet extends StatefulWidget {
  const _InventoryPeriodDiscountSheet({
    required this.initialValue,
    required this.confirmLabel,
  });

  final String initialValue;
  final String confirmLabel;

  @override
  State<_InventoryPeriodDiscountSheet> createState() =>
      _InventoryPeriodDiscountSheetState();
}

class _InventoryPeriodDiscountSheetState
    extends State<_InventoryPeriodDiscountSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final discount = extractNumbersOnly(_controller.text) ?? 0;
    Get.back<int>(result: discount < 0 ? 0 : discount);
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.6;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Descuento del periodo',
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                'Si diste descuentos durante el arqueo, ingrésalos aquí. Se '
                'restan de la utilidad en el resumen. Déjalo en 0 si no aplica.',
                style: AppDesignTextStyles.regularInter14(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
              PriceInputField(
                labelText: 'Descuento del periodo (COP)',
                controller: _controller,
                showCurrencyPrefix: false,
              ),
            ],
          ),
        ),
      ),
      footer: PrimaryButton(
        label: widget.confirmLabel,
        onPressed: _confirm,
      ),
    );
  }
}
