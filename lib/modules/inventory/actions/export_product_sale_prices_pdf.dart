import 'package:flutter/foundation.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/controllers/inventory_controller.dart';

/// Arma el catálogo de precios de venta desde el inventario en memoria.
///
/// Solo incluye productos con [ProductModel.stockUnits] mayor a 1 y precios
/// de venta configurados.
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
    if (product.stockUnits <= 1) continue;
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

/// Genera y entrega el PDF de precios de venta (productos con stock > 1).
Future<void> exportProductSalePricesPdf() async {
  final controller = InventoryController.to;
  if (controller.products.isEmpty) {
    CustomSnackbar.showFailure(
      const ValidationFailure('No hay productos registrados.'),
    );
    return;
  }

  showBlockingLoadingDialog(
    title: 'Generando catálogo…',
    subtitle: 'Preparando lista de precios de venta.',
  );
  try {
    final generatedAt = DateTime.now();
    final businessName =
        UserSessionStorageService.instance.userName.trim();
    final productsSnapshot = List<ProductModel>.from(controller.products);
    final data = await runHeavyWorkOffUi(
      () async => buildProductSalePricesCatalogData(
        products: productsSnapshot,
        businessDisplayName: businessName,
        generatedAt: generatedAt,
      ),
    );

    if (data.sections.isEmpty) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'No hay productos con stock mayor a 1 y precios de venta configurados.',
        ),
      );
      return;
    }

    final bytes = await runPdfGenerationOffUi(
      () => const ProductSalePricesPdfBuilder().build(data),
    );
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
  } finally {
    dismissBlockingLoadingDialog();
  }
}
