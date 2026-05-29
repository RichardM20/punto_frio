import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sale_product_lookup_options.dart';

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

void main() {
  final catalog = [
    _product(
      id: '1',
      name: 'Coronita',
      presentations: [
        SalePresentationModel(
          id: 'p1',
          name: 'Unidad',
          conversionFactor: 1,
          barcode: '770123',
          priceSingleCop: 1000,
        ),
      ],
    ),
    _product(
      id: '2',
      name: 'Combo alitas',
      presentations: [
        SalePresentationModel(
          id: 'p2',
          name: 'Combo',
          conversionFactor: 1,
          priceSingleCop: 2000,
        ),
      ],
    ),
  ];

  group('saleProductLookupOptions', () {
    test('matches by product name', () {
      final options = saleProductLookupOptions(
        products: catalog,
        query: 'coro',
      );
      expect(options.length, 1);
      expect(options.first.product.id, '1');
      expect(options.first.presentationId, isNull);
    });

    test('matches by presentation barcode exact', () {
      final options = saleProductLookupOptions(
        products: catalog,
        query: '770123',
      );
      expect(options.length, 1);
      expect(options.first.product.id, '1');
      expect(options.first.presentationId, 'p1');
      expect(options.first.matchedByBarcode, isTrue);
    });

    test('deduplicates name and barcode hit for same presentation', () {
      final options = saleProductLookupOptions(
        products: catalog,
        query: 'Coronita',
      );
      expect(options.length, 1);
    });
  });
}
