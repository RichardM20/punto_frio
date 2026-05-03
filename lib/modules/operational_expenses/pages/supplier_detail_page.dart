import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/operational_expenses.dart';

/// Detalle del proveedor con historial de deudas y abonos por período.
class SupplierDetailPage extends GetView<SupplierDetailController> {
  const SupplierDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de proveedor')),
      body: ResponsivePageWidth(
        child: Obx(() {
          if (controller.loading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final supplier = controller.supplier.value;
          if (supplier == null) {
            return const Center(child: Text('Proveedor no encontrado.'));
          }
          return RefreshIndicator(
            onRefresh: () => controller.refreshDetail(showLoading: false),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 120),
              children: [
                SupplierSummaryCard(
                  supplier: supplier,
                  debtPeriodTotalCop: controller.debtPeriodTotalCop,
                  paymentPeriodTotalCop: controller.paymentPeriodTotalCop,
                ),
                const SizedBox(height: 10),
                SupplierPeriodFilterRow(
                  current: controller.periodFilter.value,
                  onChanged: controller.changePeriod,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Historial de abonos',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 6),
                SupplierMovementSection(movements: controller.paymentMovements),
                const SizedBox(height: 14),
                const Text(
                  'Historial de nuevas deudas',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 6),
                SupplierMovementSection(movements: controller.debtMovements),
              ],
            ),
          );
        }),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'new-debt-btn',
            onPressed: () => _openRegisterMovementSheet(
              context,
              SupplierMovementType.newDebt,
            ),
            icon: const Icon(Icons.add_card),
            label: const Text('Nueva deuda'),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.extended(
            heroTag: 'new-payment-btn',
            onPressed: () => _openRegisterMovementSheet(
              context,
              SupplierMovementType.payment,
            ),
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Registrar abono'),
          ),
        ],
      ),
    );
  }

  Future<void> _openRegisterMovementSheet(
    BuildContext context,
    SupplierMovementType movementType,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RegisterSupplierMovementSheet(
        controller: controller,
        movementType: movementType,
      ),
    );
    if (saved == true) {
      CustomSnackbar.showSuccess(
        title: 'Movimiento registrado',
        message: 'El saldo del proveedor se actualizó correctamente.',
      );
    }
  }
}
