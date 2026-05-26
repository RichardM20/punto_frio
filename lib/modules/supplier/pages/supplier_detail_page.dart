import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/supplier/supplier.dart';

/// Detalle del proveedor con registro e historial de pagos por período.
class SupplierDetailPage extends GetView<SupplierDetailController> {
  const SupplierDetailPage({super.key});

  Future<void> _openMovementSheet(
    BuildContext context,
    SupplierMovementType movementType,
  ) async {
    final saved = await Get.bottomSheet<bool?>(
      RegisterSupplierMovementSheet(movementType: movementType),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    if (saved == true && context.mounted) {
      await controller.refreshDetail();
      final isDebt = movementType == SupplierMovementType.newDebt;
      CustomSnackbar.showSuccess(
        title: 'Movimiento registrado',
        message: isDebt
            ? 'La deuda se registró correctamente.'
            : 'El pago se registró correctamente.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = controller.loading.value;
      final supplier = controller.supplier.value;
      final paymentPeriodTotalCop = controller.paymentPeriodTotalCop.value;
      final isLoadingMovements = controller.isLoadingMovements.value;
      final movements = controller.periodMovements;
      return Scaffold(
        extendBody: true,
        backgroundColor: AppDesignColors.background,
        appBar: AppBar(
          title: const Text('Detalle de proveedor'),
          elevation: 0,
          centerTitle: true,
          backgroundColor: AppDesignColors.primary,
          foregroundColor: AppDesignColors.onPrimary,
          iconTheme: const IconThemeData(color: AppDesignColors.onPrimary),
        ),

        body: LayoutBuilder(
          builder: (context, constraints) {
            if (loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (supplier == null) {
              return const Center(child: Text('Proveedor no encontrado'));
            }
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              constraints: BoxConstraints(
                maxWidth: 480,
                maxHeight: constraints.maxHeight,
              ),
              child: Column(
                spacing: 12,
                children: [
                  SupplierDetailHeroSection(
                    supplier: supplier,
                    paymentPeriodTotalCop: paymentPeriodTotalCop,
                  ),
                  PeriodSelector(
                    onPeriodChanged: (range) =>
                        controller.refreshDetail(range: range),
                  ),

                  ContentPeriodStatTile(
                    supplier: supplier,
                    paymentPeriodTotalCop: paymentPeriodTotalCop,
                  ),
                  SupplierDetailSectionHeading(
                    icon: Icons.history,
                    title: 'Historial de movimientos',
                  ),

                  Flexible(
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 120),
                      children: [
                        if (isLoadingMovements)
                          const Center(child: CircularProgressIndicator())
                        else
                          SupplierMovementSection(movements: movements),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        bottomNavigationBar: (!loading && supplier != null)
            ? DecoratedBox(
                decoration: const BoxDecoration(color: AppDesignColors.surface),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedPrimaryButton(
                            label: 'Agregar deuda',
                            icon: Icons.receipt_long_outlined,
                            color: AppDesignColors.primary,
                            onPressed: () => _openMovementSheet(
                              context,
                              SupplierMovementType.newDebt,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Registrar pago',
                            icon: Icons.payments_outlined,
                            color: AppDesignColors.primary,
                            onPressed: () => _openMovementSheet(
                              context,
                              SupplierMovementType.payment,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
      );
    });
  }
}
