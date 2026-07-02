import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/sales/sales_shortcut_ranking_utils.dart';
import 'package:punto_frio_donde_angel/core/utils/products/configurable_sale_line_utils.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/sales/sale_shortcut_entry.dart';

void main() {
  final soldAt = DateTime(2026, 7, 1, 10);

  ProductModel productWithPresentation() {
    return ProductModel(
      id: 'prod-1',
      name: 'Poker',
      stockUnits: 100,
      minimumThreshold: 0,
      pricingMode: 'cold_only',
      sellCold: true,
      salePresentations: [
        SalePresentationModel(
          id: 'pres-6',
          name: 'Sixpack',
          conversionFactor: 6,
          priceColdCop: 12000,
        ),
      ],
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
  }

  test('aggregateWeeklyTopShortcuts ranks by units and limits to 5', () {
    final signals = [
      SaleShortcutSignal(
        productId: 'a',
        productName: 'A',
        temperature: Temperature.cold.value,
        unitsDeducted: 6,
        soldAt: soldAt,
        salePresentationId: 'p1',
        presentationName: 'Unidad',
      ),
      SaleShortcutSignal(
        productId: 'b',
        productName: 'B',
        temperature: Temperature.cold.value,
        unitsDeducted: 24,
        soldAt: soldAt,
        salePresentationId: 'p2',
        presentationName: 'Caja',
      ),
      SaleShortcutSignal(
        productId: 'a',
        productName: 'A',
        temperature: Temperature.cold.value,
        unitsDeducted: 6,
        soldAt: soldAt.add(const Duration(hours: 1)),
        salePresentationId: 'p1',
        presentationName: 'Unidad',
      ),
    ];

    final top = aggregateWeeklyTopShortcuts(signals, limit: 5);
    expect(top.length, 2);
    expect(top.first.productId, 'b');
    expect(top.first.score, 24);
    expect(top.last.productId, 'a');
    expect(top.last.score, 12);
  });

  test('mergeTodayRecentShortcutEntries prepends without duplicates', () {
    const existing = [
      SaleShortcutEntry(
        productId: 'old',
        productName: 'Old',
        temperature: 'fria',
        salePresentationId: 'pres-old',
      ),
    ];
    final signals = [
      SaleShortcutSignal(
        productId: 'new',
        productName: 'New',
        temperature: Temperature.cold.value,
        unitsDeducted: 1,
        soldAt: soldAt,
        salePresentationId: 'pres-new',
      ),
      SaleShortcutSignal(
        productId: 'old',
        productName: 'Old',
        temperature: Temperature.cold.value,
        unitsDeducted: 1,
        soldAt: soldAt,
        salePresentationId: 'pres-old',
      ),
    ];

    final merged = mergeTodayRecentShortcutEntries(
      existing: existing,
      signals: signals,
      limit: 5,
    );
    expect(merged.map((e) => e.productId).toList(), ['new', 'old']);
  });

  test('aggregateWeeklyTopShortcuts skips signals without presentation', () {
    final top = aggregateWeeklyTopShortcuts([
      SaleShortcutSignal(
        productId: 'legacy',
        productName: 'Legacy',
        temperature: Temperature.cold.value,
        unitsDeducted: 10,
        soldAt: soldAt,
        salePresentationId: '',
      ),
    ]);
    expect(top, isEmpty);
  });

  test('filterValidSaleShortcuts drops missing presentation', () {
    final product = productWithPresentation();
    const shortcuts = [
      SaleShortcutEntry(
        productId: 'prod-1',
        productName: 'Poker',
        temperature: 'fria',
        salePresentationId: 'pres-6',
        presentationName: 'Sixpack',
      ),
      SaleShortcutEntry(
        productId: 'prod-1',
        productName: 'Poker',
        temperature: 'fria',
        salePresentationId: 'missing',
        presentationName: 'Otro',
      ),
      SaleShortcutEntry(
        productId: 'missing-prod',
        productName: 'X',
        temperature: 'fria',
        salePresentationId: 'pres-x',
      ),
    ];

    final valid = filterValidSaleShortcuts(
      shortcuts: shortcuts,
      products: [product],
    );
    expect(valid.length, 1);
    expect(valid.first.salePresentationId, 'pres-6');
  });

  test('mergeSalesShortcutDisplayEntries shows 3 recent then 3 weekly', () {
    final recent = List.generate(
      4,
      (i) => SaleShortcutEntry(
        productId: 'r$i',
        productName: 'Recent $i',
        temperature: 'fria',
        salePresentationId: 'pres-r$i',
      ),
    );
    final weekly = List.generate(
      4,
      (i) => SaleShortcutEntry(
        productId: 'w$i',
        productName: 'Weekly $i',
        temperature: 'fria',
        salePresentationId: 'pres-w$i',
      ),
    );

    final merged = mergeSalesShortcutDisplayEntries(
      todayRecent: recent,
      weeklyTop: weekly,
    );
    expect(merged.length, salesShortcutDisplayTotalLimit);
    expect(merged.take(3).every((e) => e.productId.startsWith('r')), isTrue);
    expect(merged.skip(3).every((e) => e.productId.startsWith('w')), isTrue);
  });

  test('mergeSalesShortcutDisplayEntries deduplicates recent and weekly', () {
    const recent = [
      SaleShortcutEntry(
        productId: 'a',
        productName: 'Aguila',
        temperature: 'fria',
        salePresentationId: 'caja',
        presentationName: 'Caja',
      ),
    ];
    const weekly = [
      SaleShortcutEntry(
        productId: 'a',
        productName: 'Aguila',
        temperature: 'fria',
        salePresentationId: 'caja',
        presentationName: 'Caja',
      ),
      SaleShortcutEntry(
        productId: 'b',
        productName: 'Poker',
        temperature: 'fria',
        salePresentationId: 'six',
        presentationName: 'Sixpack',
      ),
    ];

    final merged = mergeSalesShortcutDisplayEntries(
      todayRecent: recent,
      weeklyTop: weekly,
    );
    expect(merged.length, 2);
    expect(merged.first.productId, 'a');
    expect(merged.last.productId, 'b');
  });

  test('salesShortcutChipLabel includes temperature for dual products', () {
    final product = ProductModel(
      id: 'dual',
      name: 'Cerveza',
      stockUnits: 10,
      minimumThreshold: 0,
      pricingMode: 'dual',
      sellCold: true,
      sellAmbient: true,
      salePresentations: [
        SalePresentationModel(
          id: 'pres-6',
          name: 'Sixpack',
          conversionFactor: 6,
          priceColdCop: 12000,
          priceAmbientCop: 11000,
        ),
      ],
      targetMarginPercentAmbient: 30,
      targetMarginPercentCold: 30,
      prices: const {},
    );
    const entry = SaleShortcutEntry(
      productId: 'dual',
      productName: 'Cerveza',
      temperature: 'fria',
      salePresentationId: 'pres-6',
      presentationName: 'Sixpack',
    );
    expect(
      salesShortcutChipLabel(entry: entry, product: product),
      'Cerveza · Sixpack · Fría',
    );
  });
}
