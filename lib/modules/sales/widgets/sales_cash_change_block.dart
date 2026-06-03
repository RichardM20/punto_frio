import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sales_cash_change.dart';

/// Campo «Pagó con» y línea de vuelto o faltante (solo informativo).
class SalesCashChangeBlock extends GetView<SalesController> {
  const SalesCashChangeBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PriceInputField(
          controller: controller.amountPaidController,
          labelText: 'PAGÓ CON (COP)',
          hintText: 'Opcional',
          prefixIcon: Icons.payments_outlined,
          showCurrencyPrefix: false,
          validator: (_) => null,
          onChanged: controller.updateAmountPaid,
        ),
        Obx(() {
          // Suscribe a total del carrito/descuento y al monto pagado.
          controller.total;
          controller.amountPaidCop.value;
          final hint = controller.cashChangeHint;
          if (!hint.showsHint || hint.amountCop == null) {
            return const SizedBox.shrink();
          }
          final amountLabel = hint.amountCop!.toCOP;
          final isShortfall =
              hint.kind == SalesCashChangeHintKind.shortfall;
          final label = isShortfall ? 'Falta: $amountLabel' : 'Vuelto: $amountLabel';
          final color = isShortfall
              ? AppDesignColors.warning
              : AppDesignColors.success;
          return Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Text(
              label,
              style: AppDesignTextStyles.semiboldInter14(color).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
        }),
      ],
    );
  }
}
