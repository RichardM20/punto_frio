import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/products/presentation_barcode_lookup.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

ProductModel _product({
  required String id,
  required String name,
  List<SalePresentationModel> presentations = const [],
}) {
  return ProductModel(
    id: id,
    name: name,
    stockUnits: 10,
    minimumThreshold: 1,
    prices: const {},
    salePresentations: presentations,
  );
}

SalePresentationModel _presentation({
  required String id,
  required String name,
  String? barcode,
}) {
  return SalePresentationModel(
    id: id,
    name: name,
    conversionFactor: 1,
    barcode: barcode,
    priceSingleCop: 1000,
  );
}

void main() {
  group('findPresentationByBarcode', () {
    final products = [
      _product(
        id: 'a',
        name: 'Coronita',
        presentations: [
          _presentation(id: 'p1', name: 'Unidad', barcode: '7701234567890'),
          _presentation(id: 'p2', name: 'Caja', barcode: '770999'),
        ],
      ),
      _product(
        id: 'b',
        name: 'Poker',
        presentations: [
          _presentation(id: 'p3', name: 'Sixpack', barcode: 'ABC-99'),
        ],
      ),
    ];

    test('returns match with exact code and presentation', () {
      final found = findPresentationByBarcode(products, '7701234567890');
      expect(found, isNotNull);
      expect(found!.product.id, 'a');
      expect(found.presentation.id, 'p1');
      expect(found.presentation.name, 'Unidad');
    });

    test('is case-insensitive', () {
      final found = findPresentationByBarcode(products, 'abc-99');
      expect(found?.product.id, 'b');
      expect(found?.presentation.id, 'p3');
    });

    test('returns null when not found or empty', () {
      expect(findPresentationByBarcode(products, '000'), isNull);
      expect(findPresentationByBarcode(products, ''), isNull);
      expect(findPresentationByBarcode(products, '   '), isNull);
    });
  });
}
