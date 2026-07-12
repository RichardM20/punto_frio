import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_status.dart';
import 'package:punto_frio_donde_angel/data/services/inventory_period/inventory_period_composer.dart';

void main() {
  test('composeLines une apertura, compras y cierre', () {
    final product = ProductModel(
      id: 'p1',
      name: 'Lager',
      stockUnits: 0,
      minimumThreshold: 0,
      unitsPerBox: 24,
      costPerBoxCOP: 24_000,
      pricingMode: 'single',
      salePresentations: [
        SalePresentationModel(
          id: 'u',
          name: 'Unidad',
          conversionFactor: 1,
          priceSingleCop: 3000,
        ),
      ],
    );

    final lines = InventoryPeriodComposer.composeLines(
      openingUnitsByProductId: {'p1': 100},
      closingUnitsByProductId: {'p1': 30},
      purchasedUnitsByProductId: {'p1': 20},
      productsById: {'p1': product},
    );

    expect(lines, hasLength(1));
    expect(lines.first.inferredSoldUnits, 90);
    expect(lines.first.inferredRevenueCop, 90 * 3000);
  });

  test('composeSnapshot expone totales del periodo', () {
    final header = InventoryPeriodModel(
      id: 'per1',
      userId: 'u1',
      status: InventoryPeriodStatus.closed,
      openedByName: 'Dueño',
      openedAt: DateTime(2026, 7, 1),
      closedAt: DateTime(2026, 7, 5),
      netMarginCop: 50_000,
      grossMarginCop: 55_000,
      periodDiscountCop: 5000,
    );
    final snapshot = InventoryPeriodComposer.composeSnapshot(
      periodHeader: header,
      lines: const [],
    );
    expect(snapshot.netMarginCop, 50_000);
    expect(snapshot.periodDiscountCop, 5000);
  });
}
