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

    test('conserva cantidades guardadas si suman el total base', () {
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
        totalStockUnits: 5,
      );
      expect(out.single.stockQuantity, 5);
    });

    test('redistribuye si cantidades guardadas no coinciden con stockUnits', () {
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
          stockQuantity: 4,
        ),
      ];
      final out = hydratePresentationStockFromTotal(
        presentations: items,
        totalStockUnits: 336,
      );
      expect(totalStockUnitsFromPresentations(out), 336);
      final byName = {for (final p in out) p.name: p.stockQuantity};
      expect(byName['Caja'], 14);
      expect(byName['Sixpack'], 0);
      expect(byName['Unidad'], 0);
    });
  });

  group('distributedPresentationQuantities', () {
    test('76 und con caja×24: 3 cajas y 4 und, sin sixpack', () {
      final items = [
        SalePresentationModel(id: 'u', name: 'Unidad', conversionFactor: 1),
        SalePresentationModel(id: 's', name: 'Sixpack', conversionFactor: 6),
        SalePresentationModel(id: 'c', name: 'Caja', conversionFactor: 24),
      ];
      final qty = distributedPresentationQuantities(
        presentations: items,
        totalStockUnits: 76,
      );
      final byName = {
        for (var i = 0; i < items.length; i++) items[i].name: qty[i],
      };
      expect(byName['Caja'], 3);
      expect(byName['Sixpack'], 0);
      expect(byName['Unidad'], 4);
    });

    test('2000 ml: 2 litros, sin galón ni mililitros sueltos', () {
      final items = [
        SalePresentationModel(id: 'ml', name: 'Mililitros', conversionFactor: 1),
        SalePresentationModel(id: 'l', name: 'Litro', conversionFactor: 1000),
        SalePresentationModel(id: 'gal', name: 'Galón', conversionFactor: 3785),
      ];
      final qty = distributedPresentationQuantities(
        presentations: items,
        totalStockUnits: 2000,
      );
      final byName = {
        for (var i = 0; i < items.length; i++) items[i].name: qty[i],
      };
      expect(byName['Galón'], 0);
      expect(byName['Litro'], 2);
      expect(byName['Mililitros'], 0);
    });

    test('3785 ml: 1 galón exacto, resto en cero', () {
      final items = [
        SalePresentationModel(id: 'ml', name: 'Mililitros', conversionFactor: 1),
        SalePresentationModel(id: 'l', name: 'Litro', conversionFactor: 1000),
        SalePresentationModel(id: 'gal', name: 'Galón', conversionFactor: 3785),
      ];
      final qty = distributedPresentationQuantities(
        presentations: items,
        totalStockUnits: 3785,
      );
      final byName = {
        for (var i = 0; i < items.length; i++) items[i].name: qty[i],
      };
      expect(byName['Galón'], 1);
      expect(byName['Litro'], 0);
      expect(byName['Mililitros'], 0);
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
