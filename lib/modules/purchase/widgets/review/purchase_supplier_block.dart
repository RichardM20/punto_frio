import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_model.dart';
import 'package:punto_frio_donde_angel/modules/purchase/actions/open_create_supplier_sheet_for_purchase.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/review/purchase_supplier_search_dropfield.dart';
import 'package:punto_frio_donde_angel/modules/supplier/supplier.dart';

/// Selector de proveedor obligatorio en el resumen de compra.
class PurchaseSupplierBlock extends GetView<PurchaseController> {
  const PurchaseSupplierBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final canCreateSupplier =
        AuthorizationService.instance.hasPermission(AppPermission.accessSuppliers);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'PROVEEDOR',
          style: AppDesignTextStyles.semiboldInter12(
            AppDesignColors.onSurfaceVariant,
          ).copyWith(letterSpacing: 0.8),
        ),
        const SizedBox(height: 4),
        Text(
          'Indica de quién surtes el inventario',
          style: AppDesignTextStyles.regularInter13(
            AppDesignColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final suppliers = SuppliersController.to.suppliers;
          if (suppliers.isEmpty) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 10,
              children: [
                Expanded(
                  child: SizedBox(
                    height: kSearchAutocompleteDropfieldHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppDesignColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppDesignColors.outlineVariant,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'No hay proveedores. Pulsa + para crear el primero.',
                            style: AppDesignTextStyles.regularInter14(
                              AppDesignColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (canCreateSupplier)
                  SearchDropfieldCompanionButton(
                    icon: Icons.person_add_outlined,
                    tooltip: 'Nuevo proveedor',
                    iconSize: 22,
                    onPressed: openCreateSupplierSheetForPurchase,
                  ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 10,
                children: [
                  Expanded(
                    child: PurchaseSupplierSearchDropfield(
                      key: ValueKey(controller.supplierSearchFieldEpoch.value),
                      textEditingController:
                          controller.supplierSearchController,
                      suppliers: suppliers.toList(),
                      onQueryChanged: controller.updateSupplierSearchQuery,
                      onSearchReset: controller.resetSupplierSearch,
                      onSupplierSelected: controller.selectSupplier,
                    ),
                  ),
                  if (canCreateSupplier)
                    SearchDropfieldCompanionButton(
                      icon: Icons.person_add_outlined,
                      tooltip: 'Nuevo proveedor',
                      iconSize: 22,
                      onPressed: openCreateSupplierSheetForPurchase,
                    ),
                ],
              ),
              Obx(() {
                final query = controller.supplierSearchQuery.value;
                if (query.isEmpty) return const SizedBox.shrink();

                final matches = suppliersForAutocompleteOptions(
                  suppliers: suppliers,
                  query: query,
                );
                if (matches.isNotEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    'Sin coincidencias',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                );
              }),
            ],
          );
        }),
        Obx(() {
          final supplier = controller.selectedSupplier.value;
          if (supplier == null) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _SelectedSupplierCard(
              supplier: supplier,
              onClear: controller.clearSelectedSupplier,
            ),
          );
        }),
      ],
    );
  }
}

class _SelectedSupplierCard extends StatelessWidget {
  const _SelectedSupplierCard({
    required this.supplier,
    required this.onClear,
  });

  final SupplierModel supplier;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final phone = supplier.phone.trim();
    final initial = supplier.name.trim().isNotEmpty
        ? supplier.name.trim().characters.first.toUpperCase()
        : '?';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.primary.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppDesignColors.primary,
              foregroundColor: AppDesignColors.onPrimary,
              child: Text(
                initial,
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    supplier.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      phone,
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Cambiar proveedor',
              onPressed: onClear,
              icon: Icon(
                Icons.close_rounded,
                color: AppDesignColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
