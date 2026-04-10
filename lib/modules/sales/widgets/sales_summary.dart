import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class SalesSummary extends GetView<SalesController> {
  const SalesSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        constraints: BoxConstraints(maxHeight: context.height * .9),
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                  alignment: AlignmentGeometry.center,
                  child: const Text(
                    'RESUMEN DE VENTA',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    controller.clearSaleDraft();
                  },
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade400,
                  ),
                ),
              ],
            ),
            const Divider(),

            // Lista de productos en el carrito
            Flexible(
              child: Obx(
                () => ListView.builder(
                  shrinkWrap: true,
                  itemCount: controller.cart.length,
                  itemBuilder: (context, index) {
                    final product = controller.cart.elementAt(index);

                    return BuildCartItem(item: product, index: index);
                  },
                ),
              ),
            ),

            const Divider(),
            PaymentMethodAccountSelector(
              paymentMethod: controller.salePaymentMethod,
              selectedAccount: controller.selectedSaleAccount,
              onSelectAccount: controller.selectSaleAccount,
              accountDropdownLabel: 'Cuenta de cobro',
              showBalanceNextToAccountName: true,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: CustomTextField(
                controller: controller.discountController,
                label: 'Descuento (COP)',
                icon: Icons.discount_outlined,
                isNumber: true,
                onChanged: controller.updateDiscount,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Aplicado: ${controller.effectiveDiscount.toCOP}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ),
            const SizedBox(height: 4),
            Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('SUBTOTAL:'),
                    Text(
                      controller.subtotalBeforeDiscount.toCOP,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('DESCUENTO:'),
                    Text(
                      '- ${controller.effectiveDiscount.toCOP}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL A COBRAR:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      controller.total.toCOP,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Obx(
              () => PrimaryButton(
                label: controller.isProcessing.value
                    ? 'PROCESANDO...'
                    : 'CONFIRMAR VENTA',
                icon: Icons.check_circle,
                onPressed: controller.isProcessing.value
                    ? () {}
                    : () {
                        Get.back(); // Cierra el bottomsheet
                        controller.confirmSale();
                      },
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
