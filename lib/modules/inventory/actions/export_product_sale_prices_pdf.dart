import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/controllers/inventory_controller.dart';

/// Arma el catálogo de precios de venta desde el inventario en memoria.
ProductSalePricesCatalogData buildProductSalePricesCatalogData({
  required List<ProductModel> products,
  required String businessDisplayName,
  required DateTime generatedAt,
}) {
  final sections = <ProductSalePricesSection>[];
  final sorted = List<ProductModel>.from(products)
    ..sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );

  for (final product in sorted) {
    if (!productHasSellableRetailPrices(product)) continue;
    sections.add(
      ProductSalePricesSection(
        productName: product.name,
        mode: product.pricingUiMode,
        rows: buildPresentationPriceRows(product),
      ),
    );
  }

  return ProductSalePricesCatalogData(
    generatedAt: generatedAt,
    businessDisplayName: businessDisplayName,
    sections: sections,
  );
}

/// Genera y entrega el PDF de precios de venta (todos los productos del stream).
Future<void> exportProductSalePricesPdf() async {
  final controller = InventoryController.to;
  if (controller.products.isEmpty) {
    CustomSnackbar.showFailure(
      const ValidationFailure('No hay productos registrados.'),
    );
    return;
  }

  final generatedAt = DateTime.now();
  final businessName =
      UserSessionStorageService.instance.userName.trim();
  final data = buildProductSalePricesCatalogData(
    products: controller.products,
    businessDisplayName: businessName,
    generatedAt: generatedAt,
  );

  if (data.sections.isEmpty) {
    CustomSnackbar.showFailure(
      const ValidationFailure('No hay precios de venta configurados.'),
    );
    return;
  }

  final bytes = await const ProductSalePricesPdfBuilder().build(data);
  final fileName = productSalePricesPdfFileName(generatedAt: generatedAt);
  final shareLabel = businessName.isEmpty
      ? 'Lista de precios de venta'
      : 'Lista de precios de venta — $businessName';

  await deliverPdfBytes(
    bytes: bytes,
    fileName: fileName,
    shareText: kIsWeb ? null : shareLabel,
  );

  CustomSnackbar.showSuccess(
    title: kIsWeb ? 'PDF descargado' : 'PDF listo',
    message: kIsWeb
        ? 'Revisa la carpeta de descargas de tu navegador.'
        : 'Elige WhatsApp u otra app para enviar el archivo.',
  );
}
