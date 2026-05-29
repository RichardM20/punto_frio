import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_barcode_lookup.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';

ProductModel _product({required String id, String? barcode}) {
  return ProductModel(
    id: id,
    name: 'Product $id',
    stockUnits: 10,
    minimumThreshold: 0,
    prices: const {},
    barcode: barcode,
  );
}

void main() {
  group('findProductByBarcode', () {
    final products = [
      _product(id: 'a', barcode: '7701234567890'),
      _product(id: 'b', barcode: 'ABC-99'),
    ];

    test('returns match with exact code', () {
      final found = findProductByBarcode(products, '7701234567890');
      expect(found?.id, 'a');
    });

    test('is case-insensitive', () {
      final found = findProductByBarcode(products, 'abc-99');
      expect(found?.id, 'b');
    });

    test('returns null when not found or empty', () {
      expect(findProductByBarcode(products, '000'), isNull);
      expect(findProductByBarcode(products, ''), isNull);
      expect(findProductByBarcode(products, '   '), isNull);
    });
  });
}
