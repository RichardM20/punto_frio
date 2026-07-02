import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_category_catalog.dart';
import 'package:punto_frio_donde_angel/data/mappers/configurable_product_mapper.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;
import 'package:punto_frio_donde_angel/data/services/inventory/product_firestore_service.dart';

void main() {
  const userId = 'user_cfg_1';

  Future<({ProductFirestoreService svc, FakeFirebaseFirestore fs})>
  createContext() async {
    final fake = FakeFirebaseFirestore();
    final fb = FirebaseService(firestore: fake);
    final svc = ProductFirestoreService(firebaseService: fb);
    return (svc: svc, fs: fake);
  }

  group('ConfigurableProductMapper + ProductFirestoreService', () {
    test(
      'guarda producto configurable en products con sale_presentations',
      () async {
        final ctx = await createContext();
        final product = ConfigurableProductMapper.fromConfigureDraft(
          productId: null,
          name: 'Alitas BBQ',
          costReferenceTemplateId: 'unidad',
          costReferenceInputCop: 2000,
          description: 'Pollo marinado',
          categoryId: kCategoryIdOtros,
          categoryOtherLabel: 'Alitas',
          baseUnitType: kBaseUnitUnidad,
          sellCold: false,
          sellAmbient: false,
          pricingUiMode: ProductPricingUiMode.single,
          costPerBaseUnitCop: 2000,
          unitsPerBox: 24,
          presentations: [
            SalePresentationModel(
              id: 'pres_1',
              name: 'Unidad',
              conversionFactor: 1,
              priceSingleCop: 3500,
              stockQuantity: 10,
            ),
          ],
          stockUnits: 10,
          minimumThreshold: 5,
        );

        await ctx.svc.addProduct(data: product.toFirestore(), userId: userId);

        final docs = await ctx.fs.collection(names.collectionNameProduct).get();
        expect(docs.docs.length, 1);
        final data = docs.docs.first.data();

        expect(data['name'], 'Alitas BBQ');
        expect(data['description'], 'Pollo marinado');
        expect(data['category_id'], kCategoryIdOtros);
        expect(data['category_other_label'], 'Alitas');
        expect(data['base_unit_type'], kBaseUnitUnidad);
        expect(data['pricing_mode'], 'single');
        expect(data['sell_cold'], false);
        expect(data['sell_ambient'], false);
        expect(data['cost_per_base_unit_cop'], 2000);
        expect(data['stockUnits'], 10);
        expect(data['minimumThreshold'], 5);
        expect(data['user_id'], userId);

        final salePres = data['sale_presentations'] as List;
        expect(salePres.length, 1);
        expect(salePres.first['name'], 'Unidad');
        expect(salePres.first['price_single_cop'], 3500);
        expect(salePres.first['stock_quantity'], 10);
        expect(data.containsKey('prices'), isFalse);
        expect(data.containsKey('costPerBoxCOP'), isFalse);
        expect(data.containsKey('targetMarginPercentAmbient'), isFalse);
        expect(data.containsKey('targetMarginPercentCold'), isFalse);

        final loaded = ProductModel.fromFirestore(data, docs.docs.first.id);
        expect(loaded.pricingMode, isNotEmpty);
        expect(loaded.salePresentations.length, 1);
        expect(loaded.salePresentations.first.priceSingleCop, 3500);
        expect(loaded.salePresentations.first.stockQuantity, 10);
      },
    );

    test('round-trip gramos: costo base y stock mínimo', () async {
      final ctx = await createContext();
      final product = ConfigurableProductMapper.fromConfigureDraft(
        productId: null,
        name: 'Harina',
        costReferenceTemplateId: 'unidad',
        costReferenceInputCop: 15500,
        description: '',
        categoryId: 'abarrotes',
        categoryOtherLabel: null,
        baseUnitType: kBaseUnitGramos,
        sellCold: false,
        sellAmbient: false,
        pricingUiMode: ProductPricingUiMode.single,
        costPerBaseUnitCop: 15.5,
        unitsPerBox: 24,
        presentations: [
          SalePresentationModel(
            id: 'p1',
            name: 'Kilogramos',
            conversionFactor: 1000,
            priceSingleCop: 25000,
          ),
        ],
        stockUnits: 2500,
        minimumThreshold: 500,
      );

      await ctx.svc.addProduct(data: product.toFirestore(), userId: userId);
      final snap = await ctx.fs.collection(names.collectionNameProduct).get();
      final data = snap.docs.first.data();

      expect(data['base_unit_type'], kBaseUnitGramos);
      expect(data['cost_per_base_unit_cop'], 15.5);
      expect(data['minimumThreshold'], 500);
      expect(data['stockUnits'], 2500);
    });

    test('actualiza producto existente y respeta price_is_manual', () async {
      final ctx = await createContext();
      final created = ConfigurableProductMapper.fromConfigureDraft(
        productId: null,
        name: 'Refresco',
        description: '',
        categoryId: 'bebidas',
        categoryOtherLabel: null,
        baseUnitType: kBaseUnitUnidad,
        sellCold: true,
        sellAmbient: false,
        pricingUiMode: ProductPricingUiMode.coldOnly,
        costPerBaseUnitCop: 1000,
        costReferenceTemplateId: 'unidad',
        costReferenceInputCop: 1000,
        unitsPerBox: 24,
        presentations: [
          SalePresentationModel(
            id: 'p1',
            name: 'Unidad',
            conversionFactor: 1,
            priceColdCop: 5000,
            priceIsManualCold: true,
          ),
        ],
        stockUnits: 20,
        minimumThreshold: 5,
      );
      await ctx.svc.addProduct(data: created.toFirestore(), userId: userId);
      final snap = await ctx.fs.collection(names.collectionNameProduct).get();
      final docId = snap.docs.first.id;

      final updated = ConfigurableProductMapper.fromConfigureDraft(
        productId: docId,
        name: 'Refresco XL',
        description: 'Nuevo',
        categoryId: 'bebidas',
        categoryOtherLabel: null,
        baseUnitType: kBaseUnitUnidad,
        sellCold: true,
        sellAmbient: false,
        pricingUiMode: ProductPricingUiMode.coldOnly,
        costPerBaseUnitCop: 1200,
        costReferenceTemplateId: 'unidad',
        costReferenceInputCop: 1200,
        unitsPerBox: 24,
        presentations: [
          SalePresentationModel(
            id: 'p1',
            name: 'Unidad',
            conversionFactor: 1,
            priceColdCop: 5000,
            priceIsManualCold: true,
          ),
        ],
        stockUnits: 30,
        minimumThreshold: 8,
      );
      await ctx.svc.updateProduct(
        productId: docId,
        data: updated.toFirestore(),
        userId: userId,
      );

      final data =
          (await ctx.fs
                  .collection(names.collectionNameProduct)
                  .doc(docId)
                  .get())
              .data()!;
      expect(data['name'], 'Refresco XL');
      expect(data['stockUnits'], 30);
      expect(data['minimumThreshold'], 8);
      final pres = (data['sale_presentations'] as List).first as Map;
      expect(pres['price_is_manual_cold'], true);
      expect(pres['price_cold_cop'], 5000);
    });
  });

  group('inferCostReference', () {
    test('mililitros sin referencia guardada no usa plantilla unidad', () {
      final product = ProductModel(
        id: 'p1',
        name: 'Aceite',
        stockUnits: 1000,
        minimumThreshold: 0,
        baseUnitType: kBaseUnitMililitros,
        pricingMode: 'single',
        costPerBaseUnitCop: 50,
        prices: {},
      );
      final ref = ConfigurableProductMapper.inferCostReference(
        product: product,
      );
      expect(ref.templateId, 'mililitros');
    });
  });
}
