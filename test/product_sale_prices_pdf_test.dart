import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/product_sale_prices_pdf_builder.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_sale_price_rows.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_sale_prices_catalog_data.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/modules/inventory/actions/export_product_sale_prices_pdf.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

void main() {
  test('ProductSalePricesPdfBuilder produces valid PDF bytes', () async {
    final data = ProductSalePricesCatalogData(
      generatedAt: DateTime(2026, 6, 4, 14, 0),
      businessDisplayName: 'Mi negocio',
      sections: [
        ProductSalePricesSection(
          productName: 'Cerveza X',
          mode: ProductPricingUiMode.dual,
          rows: const [
            PresentationPriceRow(
              name: 'Unidad',
              priceAmbient: 5000,
              priceCold: 5500,
            ),
          ],
        ),
        ProductSalePricesSection(
          productName: 'Snack Y',
          mode: ProductPricingUiMode.single,
          rows: const [
            PresentationPriceRow(name: 'Unidad', priceSingle: 3000),
          ],
        ),
      ],
    );

    final bytes = await const ProductSalePricesPdfBuilder().build(data);
    expect(bytes.isNotEmpty, isTrue);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('ProductSalePricesPdfBuilder handles empty sections', () async {
    final bytes = await const ProductSalePricesPdfBuilder().build(
      ProductSalePricesCatalogData(
        generatedAt: DateTime(2026, 6, 4),
        sections: [],
      ),
    );
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('buildProductSalePricesCatalogData filters products without prices', () {
    final products = [
      ProductModel(
        id: 'a',
        name: 'Zebra',
        stockUnits: 10,
        minimumThreshold: 0,
        prices: const {},
        salePresentations: [
          SalePresentationModel(
            id: 'u',
            name: 'Unidad',
            conversionFactor: 1,
            priceColdCop: 1000,
            priceAmbientCop: 1100,
          ),
        ],
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      ),
      ProductModel(
        id: 'b',
        name: 'Alpha',
        stockUnits: 5,
        minimumThreshold: 0,
        prices: const {},
        salePresentations: [
          SalePresentationModel(
            id: 'u',
            name: 'Unidad',
            conversionFactor: 1,
          ),
        ],
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      ),
    ];

    final data = buildProductSalePricesCatalogData(
      products: products,
      businessDisplayName: 'Test',
      generatedAt: DateTime(2026, 1, 1),
    );

    expect(data.sections.length, 1);
    expect(data.sections.first.productName, 'Zebra');
  });

  test('buildProductSalePricesCatalogData excludes products with stock <= 1', () {
    final products = [
      ProductModel(
        id: 'a',
        name: 'Con stock',
        stockUnits: 2,
        minimumThreshold: 0,
        prices: const {},
        salePresentations: [
          SalePresentationModel(
            id: 'u',
            name: 'Unidad',
            conversionFactor: 1,
            priceColdCop: 1000,
            priceAmbientCop: 1100,
          ),
        ],
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      ),
      ProductModel(
        id: 'b',
        name: 'Sin stock',
        stockUnits: 1,
        minimumThreshold: 0,
        prices: const {},
        salePresentations: [
          SalePresentationModel(
            id: 'u',
            name: 'Unidad',
            conversionFactor: 1,
            priceColdCop: 2000,
            priceAmbientCop: 2100,
          ),
        ],
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      ),
      ProductModel(
        id: 'c',
        name: 'Agotado',
        stockUnits: 0,
        minimumThreshold: 0,
        prices: const {},
        salePresentations: [
          SalePresentationModel(
            id: 'u',
            name: 'Unidad',
            conversionFactor: 1,
            priceColdCop: 3000,
            priceAmbientCop: 3100,
          ),
        ],
        pricingMode: 'dual',
        sellCold: true,
        sellAmbient: true,
      ),
    ];

    final data = buildProductSalePricesCatalogData(
      products: products,
      businessDisplayName: 'Test',
      generatedAt: DateTime(2026, 1, 1),
    );

    expect(data.sections.length, 1);
    expect(data.sections.first.productName, 'Con stock');
  });
}
