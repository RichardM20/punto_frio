import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sale_product_lookup_options.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_product_search_dropfield.dart';
import 'package:punto_frio_donde_angel/modules/sales/widgets/sales_shortcut_chips_bar.dart';

/// Buscador de productos para ventas: dropfield custom + escáner en móvil.
class SalesProductLookupField extends GetView<SalesController> {
  SalesProductLookupField({super.key});

  final _inventory = InventoryController.to;

  void _scanBarcode() {
    openBarcodeScannerSheet(
      onCodeDetected: (code) {
        final products = _inventory.products.toList();
        final match = controller.resolvePresentationByBarcode(products, code);
        controller.openSaleLineForBarcodeMatch(match);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: Obx(
                  () => SalesProductSearchDropfield(
                    key: ValueKey(controller.saleSearchFieldEpoch.value),
                    textEditingController: _inventory.productSearchController,
                    products: _inventory.products.toList(),
                    onQueryChanged: controller.updateProductSearchQuery,
                    onSearchReset: controller.resetProductSearch,
                    onOptionSelected: controller.openSaleLineForLookupOption,
                  ),
                ),
              ),
              if (!kIsWeb) _SalesBarcodeScannerButton(onTap: _scanBarcode),
            ],
          ),
          Obx(() {
            if (controller.isLoadingShortcuts.value) {
              return const SalesShortcutChipsLoadingBar(topPadding: 4);
            }

            final shortcuts = mergeSalesShortcutDisplayEntries(
              todayRecent: controller.todayRecentShortcuts.toList(),
              weeklyTop: controller.weeklyTopShortcuts.toList(),
            );
            if (shortcuts.isEmpty) return const SizedBox.shrink();
            return SalesShortcutChipsBar(
              title: 'Atajos rápidos',
              entries: shortcuts,
              topPadding: 4,
            );
          }),
          Obx(() {
            final query = controller.productSearchQuery.value;
            if (query.isEmpty) return const SizedBox.shrink();

            final options = saleProductLookupOptions(
              products: _inventory.products.toList(),
              query: query,
            );
            if (options.isNotEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Text(
                'Sin coincidencias',
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SalesBarcodeScannerButton extends StatelessWidget {
  const _SalesBarcodeScannerButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppDesignColors.primary,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(
            Icons.qr_code_scanner,
            color: AppDesignColors.onPrimary,
            size: 24,
          ),
        ),
      ),
    );
  }
}
