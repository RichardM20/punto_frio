import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/pdf_multi_page_limits.dart';
import 'package:punto_frio_donde_angel/core/utils/pdf/product_sale_prices_pdf_builder.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_sale_price_rows.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_sale_prices_catalog_table.dart';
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

  test('flattenCatalogSections expands dual product with two presentations', () {
    const sections = [
      ProductSalePricesSection(
        productName: 'Cerveza',
        mode: ProductPricingUiMode.dual,
        rows: [
          PresentationPriceRow(
            name: 'Unidad',
            priceAmbient: 5000,
            priceCold: 5500,
          ),
          PresentationPriceRow(
            name: 'Sixpack',
            priceAmbient: 28000,
            priceCold: 30000,
          ),
        ],
      ),
    ];

    final rows = flattenCatalogSections(sections);

    expect(rows.length, 2);
    expect(rows[0].productName, 'Cerveza');
    expect(rows[0].presentationName, 'Unidad');
    expect(rows[1].presentationName, 'Sixpack');
    expect(rows.every((r) => r.mode == ProductPricingUiMode.dual), isTrue);
  });

  test('resolveCatalogTableColumns unions single and dual modes', () {
    const sections = [
      ProductSalePricesSection(
        productName: 'Dual',
        mode: ProductPricingUiMode.dual,
        rows: [
          PresentationPriceRow(
            name: 'Unidad',
            priceAmbient: 5000,
            priceCold: 5500,
          ),
        ],
      ),
      ProductSalePricesSection(
        productName: 'Single',
        mode: ProductPricingUiMode.single,
        rows: [PresentationPriceRow(name: 'Unidad', priceSingle: 3000)],
      ),
    ];

    final columns = resolveCatalogTableColumns(sections);

    expect(columns.showSingle, isTrue);
    expect(columns.showAmbient, isTrue);
    expect(columns.showCold, isTrue);
  });

  test('catalog table rows do not include barcode fields', () {
    const sections = [
      ProductSalePricesSection(
        productName: 'Producto',
        mode: ProductPricingUiMode.single,
        rows: [PresentationPriceRow(name: 'Unidad', priceSingle: 2500)],
      ),
    ];

    final rows = flattenCatalogSections(sections);
    final rowJson = rows.first.prices.toString();

    expect(rowJson.contains('barcode'), isFalse);
    expect(rowJson.contains('codigo'), isFalse);
    expect(rowJson.contains('código'), isFalse);
  });

  test('ProductSalePricesPdfBuilder handles large catalogs without page limit error',
      () async {
    final rows = List<ProductSalePricesSection>.generate(
      120,
      (index) => ProductSalePricesSection(
        productName: 'Producto $index',
        mode: ProductPricingUiMode.single,
        rows: const [
          PresentationPriceRow(name: 'Unidad', priceSingle: 2500),
          PresentationPriceRow(name: 'Sixpack', priceSingle: 14000),
        ],
      ),
    );

    final data = ProductSalePricesCatalogData(
      generatedAt: DateTime(2026, 6, 4, 14, 0),
      businessDisplayName: 'Mi negocio',
      sections: rows,
    );

    final bytes = await const ProductSalePricesPdfBuilder().build(data);
    expect(bytes.isNotEmpty, isTrue);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('pdfMultiPageMaxPagesForTableRows scales with row count', () {
    expect(pdfMultiPageMaxPagesForTableRows(50), 20);
    expect(pdfMultiPageMaxPagesForTableRows(800), greaterThan(20));
    expect(pdfMultiPageMaxPagesForTableRows(800), lessThanOrEqualTo(1000));
  });
}
