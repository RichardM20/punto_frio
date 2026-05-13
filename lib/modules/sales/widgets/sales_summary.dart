import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class SalesSummary extends GetView<SalesController> {
  const SalesSummary({super.key});

  /// Abre el diálogo de alta de tramo y añade el resultado al controlador de ventas.
  Future<void> _openAddSalePaymentSplitSheet() async {
    if (controller.salePaymentSplits.length >= 2) return;
    final allocated = controller.salePaymentSplits.fold<int>(
      0,
      (a, s) => a + s.amountCop,
    );
    final result = await showAddPaymentSplitDialog(
      lockedAccountType: PaymentSplit.lockedTypeForSecondSplit(
        controller.salePaymentSplits,
      ),
      excludedAccountIds: PaymentSplit.usedFinancialAccountIds(
        controller.salePaymentSplits,
      ),
      totalDueCop: controller.total,
      totalDueLabel: 'Total a cobrar',
      alreadyAllocatedCop: allocated,
    );
    if (result != null) {
      controller.salePaymentSplits.add(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: true,
      child: Container(
        constraints: BoxConstraints(maxHeight: context.height * .8),
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

              Obx(
                () => ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.cart.length,
                  itemBuilder: (context, index) {
                    final product = controller.cart.elementAt(index);
                    return BuildCartItem(item: product, index: index);
                  },
                ),
              ),
              const Divider(height: 12),

              Obx(() {
                if (controller.salePaymentSplits.isEmpty) {
                  return Text(
                    'Aún no hay métodos de pago. Usa el botón de abajo.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  );
                }
                return PaymentSplitCard(
                  salePaymentSplits: controller.salePaymentSplits,
                  amountColor: Colors.green.shade700,
                  onRemove: (index) => controller.removeSalePaymentSplit(index),
                );
              }),
              Obx(() {
                if (controller.salePaymentSplits.length >= 2) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openAddSalePaymentSplitSheet,
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar método de pago'),
                    ),
                  ),
                );
              }),
              Obx(() {
                if (controller.salePaymentSplits.length != 2) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: TextButton(
                    onPressed: controller.splitSalePaymentsFiftyFifty,
                    child: const Text('Repartir 50/50'),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: PriceInputField(
                  controller: controller.discountController,
                  labelText: 'Descuento (COP)',
                  prefixIcon: Icons.discount_outlined,
                  validator: (_) => null,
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

              const Divider(height: 0),
              Obx(
                () => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.calendar_today_outlined,
                    color: Colors.grey.shade700,
                  ),
                  title: const Text('Fecha de venta'),
                  subtitle: Text(
                    formatSupplierPeriodDayRangeLabel(
                      controller.saleBusinessDate.value,
                    ),
                    style: TextStyle(
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: Colors.grey.shade500,
                  ),
                  onTap: () => controller.pickSaleBusinessDate(context),
                ),
              ),
              const Divider(height: 1),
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
              Obx(() {
                final busy = controller.isProcessing.value;
                final ok = controller.salePaymentsMatchTotal;
                return PrimaryButton(
                  isLoading: busy,
                  label: 'CONFIRMAR VENTA',
                  icon: Icons.check_circle,
                  onPressed: busy || !ok
                      ? null
                      : () {
                          controller.confirmSale();
                        },
                );
              }),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
