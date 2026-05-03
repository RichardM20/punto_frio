import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/operational_expenses/operational_expenses.dart';

/// Listado de proveedores con saldo global adeudado.
class SuppliersPage extends GetView<SuppliersController> {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proveedores')),
      body: ResponsivePageWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 8),
              child: CustomTextField(
                controller: controller.searchController,
                label: 'Buscar proveedor',
                icon: Icons.search,
                validator: (_) => null,
              ),
            ),
            Obx(
              () => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saldo total adeudado',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.totalOutstandingCop.toCOP,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                final list = controller.visibleSuppliers;
                if (list.isEmpty) {
                  return const Center(
                    child: Text('No hay proveedores registrados.'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final supplier = list[index];
                    return SupplierListItemCard(
                      supplier: supplier,
                      onTap: () =>
                          Get.toNamed(Routes.supplierDetailPath(supplier.id)),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.SUPPLIER_CREATE),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
    );
  }
}
