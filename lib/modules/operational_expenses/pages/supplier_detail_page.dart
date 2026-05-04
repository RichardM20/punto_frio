import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/operational_expenses.dart';

/// Detalle del proveedor con registro e historial de pagos por período.
class SupplierDetailPage extends GetView<SupplierDetailController> {
  const SupplierDetailPage({super.key});

  Future<void> _openMovementSheet(BuildContext context) async {
    final saved = await Get.bottomSheet<bool?>(
      RegisterSupplierMovementSheet(controller: controller),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    if (saved == true && context.mounted) {
      await controller.refreshDetail(showLoading: false);
      CustomSnackbar.showSuccess(
        title: 'Movimiento registrado',
        message: 'El pago se registró correctamente.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Obx(() {
      final loading = controller.loading.value;
      final supplier = controller.supplier.value;

      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        appBar: AppBar(
          title: const Text('Detalle de proveedor'),
          elevation: 0,
          centerTitle: true,
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          iconTheme: IconThemeData(color: cs.onPrimary),
        ),
        bottomNavigationBar: (!loading && supplier != null)
            ? Material(
                elevation: 12,
                color: cs.surface,
                surfaceTintColor: Colors.transparent,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Registrar pago',
                            icon: Icons.payments_outlined,
                            color: cs.primary,
                            onPressed: () => _openMovementSheet(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 480,
                  maxHeight: constraints.maxHeight,
                ),
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : supplier == null
                    ? const Center(child: Text('Proveedor no encontrado.'))
                    : Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            child: Column(
                              children: [
                                SupplierDetailHeroSection(
                                  supplier: supplier,
                                  paymentPeriodTotalCop:
                                      controller.paymentPeriodTotalCop,
                                ),
                                const SizedBox(height: 12),
                                SupplierPeriodFilterRow(
                                  current: controller.periodFilter.value,
                                  onChanged: controller.changePeriod,
                                ),
                                const SizedBox(height: 20),
                                SupplierDetailSectionHeading(
                                  icon: Icons.payments_outlined,
                                  title: 'Historial de pagos',
                                ),
                              ],
                            ),
                          ),

                          Flexible(
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              children: [
                                SupplierMovementSection(
                                  movements: controller.paymentMovements,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
      );
    });
  }
}
