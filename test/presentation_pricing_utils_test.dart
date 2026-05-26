import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/core/utils/products/presentation_pricing_utils.dart';

void main() {
  group('hydratePresentationStockFromTotal', () {
    test('una presentación factor 1 reparte stockUnits en cantidad', () {
      final items = [
        SalePresentationModel(
          id: 'a',
          name: 'Unidad',
          conversionFactor: 1,
        ),
      ];
      final out = hydratePresentationStockFromTotal(
        presentations: items,
        totalStockUnits: 998,
      );
      expect(out.single.stockQuantity, 998);
    });

    test('varias presentaciones: reparto visual que suma el total base', () {
      final items = [
        SalePresentationModel(
          id: 'u',
          name: 'Unidad',
          conversionFactor: 1,
        ),
        SalePresentationModel(
          id: 's',
          name: 'Sixpack',
          conversionFactor: 6,
        ),
        SalePresentationModel(
          id: 'c',
          name: 'Caja',
          conversionFactor: 24,
        ),
      ];
      final out = hydratePresentationStockFromTotal(
        presentations: items,
        totalStockUnits: 998,
      );
      expect(totalStockUnitsFromPresentations(out), 998);
      final byName = {for (final p in out) p.name: p.stockQuantity};
      expect(byName['Caja'], 41);
      expect(byName['Sixpack'], 2);
      expect(byName['Unidad'], 2);
    });

    test('no sobrescribe si ya hay cantidades guardadas', () {
      final items = [
        SalePresentationModel(
          id: 'a',
          name: 'Unidad',
          conversionFactor: 1,
          stockQuantity: 5,
        ),
      ];
      final out = hydratePresentationStockFromTotal(
        presentations: items,
        totalStockUnits: 998,
      );
      expect(out.single.stockQuantity, 5);
    });
  });

  group('totalStockUnitsFromPresentations', () {
    test('suma cantidad × factor por presentación', () {
      final items = [
        SalePresentationModel(
          id: 'a',
          name: 'Unidad',
          conversionFactor: 1,
          stockQuantity: 10,
        ),
        SalePresentationModel(
          id: 'b',
          name: 'Sixpack',
          conversionFactor: 6,
          stockQuantity: 2,
        ),
      ];
      expect(totalStockUnitsFromPresentations(items), 10 + 2 * 6);
    });
  });

  group('presentationCostCop', () {
    test('multiplica costo base por factor', () {
      expect(
        presentationCostCop(costPerBaseUnitCop: 2000, conversionFactor: 6),
        12000,
      );
    });
  });

  group('costPerBaseUnitFromPresentationCost', () {
    test('costo base con 2 decimales sin perder caja al recomponer', () {
      final base = costPerBaseUnitFromPresentationCost(
        costPresentationCop: 37000,
        referenceConversionFactor: 24,
      );
      expect(base, 1541.67);
      expect(
        presentationCostCop(costPerBaseUnitCop: base, conversionFactor: 24),
        37000,
      );
    });
  });
}
