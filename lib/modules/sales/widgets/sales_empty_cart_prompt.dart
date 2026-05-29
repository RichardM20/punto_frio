import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';
import 'package:punto_frio_donde_angel/modules/sales/controllers/sales_controller.dart';

/// Estado vacío del carrito: invita a buscar o escanear productos.
class SalesEmptyCartPrompt extends GetView<SalesController> {
  const SalesEmptyCartPrompt({super.key});

  void _scanBarcode() {
    openBarcodeScannerSheet(
      onCodeDetected: (code) {
        final products = InventoryController.to.products.toList();
        final match = controller.resolvePresentationByBarcode(products, code);
        controller.openSaleLineForBarcodeMatch(match);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            Icon(
              Icons.shopping_basket_outlined,
              size: 64,
              color: AppDesignColors.onSurfaceVariant.withValues(alpha: 0.45),
            ),
            Text(
              'Agrega productos a la venta',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.boldInter14(
                AppDesignColors.onSurface,
              ).copyWith(fontSize: 18),
            ),
            Text(
              'Usa el buscador de arriba o escanea el código de barras de la presentación.',
              textAlign: TextAlign.center,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ).copyWith(height: 1.4, fontSize: 14),
            ),
            if (!kIsWeb)
              PrimaryButton(
                label: 'Escanear código',
                icon: Icons.qr_code_scanner,
                color: AppDesignColors.primary,
                onPressed: _scanBarcode,
              ),
          ],
        ),
      ),
    );
  }
}
