import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/services/preferences_storage.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';
import 'package:punto_frio_donde_angel/data/mappers/configurable_product_mapper.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_status.dart';
import 'package:punto_frio_donde_angel/data/repositories/inventory/producto_repository.dart';
import 'package:punto_frio_donde_angel/data/repositories/inventory_period/inventory_period_repository.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;
import 'package:punto_frio_donde_angel/data/services/inventory/product_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/inventory_period/inventory_period_firestore_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const userId = 'owner_repo_1';

  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // La sesión (tenant) se lee desde UserSessionStorageService, que persiste en
    // secure storage + shared prefs; los mockeamos para poder fijar el owner.
    SharedPreferences.setMockInitialValues({});
    PreferencesStorage.instance.resetSharedPreferencesCacheForTest();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
    await UserSessionStorageService.instance.saveSessionUser(
      userId: userId,
      userName: 'Dueño',
      role: AppRole.owner,
    );
  });

  InventoryPeriodRepository buildRepo(FakeFirebaseFirestore fake) {
    final fb = FirebaseService(firestore: fake);
    final productRepo = ProductRepository(
      productService: ProductFirestoreService(firebaseService: fb),
      userSessionStorage: UserSessionStorageService.instance,
    );
    return InventoryPeriodRepository(
      periodService: InventoryPeriodFirestoreService(firebaseService: fb),
      productRepository: productRepo,
      userSessionStorage: UserSessionStorageService.instance,
    );
  }

  Future<void> seedProduct(
    FakeFirebaseFirestore fake, {
    required String id,
    required String name,
    required int stock,
    int priceSingleCop = 3500,
    int costPerBaseUnitCop = 2000,
  }) async {
    final product = ConfigurableProductMapper.fromConfigureDraft(
      productId: null,
      name: name,
      costReferenceTemplateId: 'unidad',
      costReferenceInputCop: costPerBaseUnitCop,
      description: '',
      categoryId: 'bebidas',
      categoryOtherLabel: null,
      baseUnitType: kBaseUnitUnidad,
      sellCold: false,
      sellAmbient: false,
      pricingUiMode: ProductPricingUiMode.single,
      costPerBaseUnitCop: costPerBaseUnitCop.toDouble(),
      unitsPerBox: 24,
      presentations: [
        SalePresentationModel(
          id: 'pres_$id',
          name: 'Unidad',
          conversionFactor: 1,
          priceSingleCop: priceSingleCop,
        ),
      ],
      stockUnits: stock,
      minimumThreshold: 0,
    );
    await fake.collection(names.collectionNameProduct).doc(id).set({
      ...product.toFirestore(),
      'user_id': userId,
    });
  }

  Future<Map<String, dynamic>> productData(
    FakeFirebaseFirestore fake,
    String id,
  ) async {
    final doc = await fake.collection(names.collectionNameProduct).doc(id).get();
    return doc.data()!;
  }

  Future<List<Map<String, dynamic>>> periodDocs(FakeFirebaseFirestore fake) async {
    final snap = await fake.collection(names.collectionNameInventoryPeriods).get();
    return snap.docs.map((d) => d.data()).toList();
  }

  group('InventoryPeriodRepository.performInstantCount', () {
    test('mapea faltante (enApp − físico) y actualiza stockUnits al conteo', () async {
      final fake = FakeFirebaseFirestore();
      await seedProduct(fake, id: 'p1', name: 'Aguila', stock: 100);
      final repo = buildRepo(fake);

      final snap = await repo.performInstantCount(
        physicalByProductId: {'p1': 90},
      );

      final line = snap.lines.single;
      expect(line.openingUnits, 100);
      expect(line.closingUnits, 90);
      expect(line.purchasedUnits, 0);
      expect(line.inferredSoldUnits, 10);
      expect(line.hasCountAnomaly, isFalse);
      expect(line.referenceSalePricePerUnitCop, greaterThan(0));
      expect(line.inferredRevenueCop, 10 * line.referenceSalePricePerUnitCop);
      expect(snap.totalInferredSoldUnits, 10);

      expect((await productData(fake, 'p1'))['stockUnits'], 90);

      final periods = await periodDocs(fake);
      expect(periods, hasLength(1));
      expect(periods.single['status'], InventoryPeriodStatus.closed.value);
      expect(periods.single['is_instant_count'], true);
      expect(periods.single['days_in_period'], 1);
      expect(periods.single['purchase_count'], 0);
    });

    test('sobrante (físico > enApp) marca anomalía y no suma ventas', () async {
      final fake = FakeFirebaseFirestore();
      await seedProduct(fake, id: 'p1', name: 'Poker', stock: 50);
      final repo = buildRepo(fake);

      final snap = await repo.performInstantCount(
        physicalByProductId: {'p1': 60},
      );

      final line = snap.lines.single;
      expect(line.inferredSoldUnits, -10);
      expect(line.hasCountAnomaly, isTrue);
      expect(line.inferredRevenueCop, 0);
      expect(snap.anomalyProductCount, 1);
      expect((await productData(fake, 'p1'))['stockUnits'], 60);
    });

    test('producto sin conteo físico conserva su stock (closing = enApp)', () async {
      final fake = FakeFirebaseFirestore();
      await seedProduct(fake, id: 'p1', name: 'Aguila', stock: 100);
      await seedProduct(fake, id: 'p2', name: 'Budweiser', stock: 30);
      final repo = buildRepo(fake);

      final snap = await repo.performInstantCount(
        physicalByProductId: {'p1': 80},
      );

      final p2 = snap.lines.firstWhere((l) => l.productId == 'p2');
      expect(p2.openingUnits, 30);
      expect(p2.closingUnits, 30);
      expect(p2.inferredSoldUnits, 0);
      expect((await productData(fake, 'p2'))['stockUnits'], 30);
      expect((await productData(fake, 'p1'))['stockUnits'], 80);
    });

    test('físico negativo se recorta a 0', () async {
      final fake = FakeFirebaseFirestore();
      await seedProduct(fake, id: 'p1', name: 'Aguila', stock: 20);
      final repo = buildRepo(fake);

      final snap = await repo.performInstantCount(
        physicalByProductId: {'p1': -5},
      );

      final line = snap.lines.single;
      expect(line.closingUnits, 0);
      expect(line.inferredSoldUnits, 20);
      expect((await productData(fake, 'p1'))['stockUnits'], 0);
    });

    test('descuento del periodo reduce el margen neto', () async {
      final fake = FakeFirebaseFirestore();
      await seedProduct(fake, id: 'p1', name: 'Aguila', stock: 100);
      final repo = buildRepo(fake);

      final snap = await repo.performInstantCount(
        physicalByProductId: {'p1': 90},
        periodDiscountCop: 5000,
      );

      expect(snap.periodDiscountCop, 5000);
      expect(snap.netMarginCop, snap.grossMarginCop - 5000);
    });

    test('descuento negativo se recorta a 0', () async {
      final fake = FakeFirebaseFirestore();
      await seedProduct(fake, id: 'p1', name: 'Aguila', stock: 100);
      final repo = buildRepo(fake);

      final snap = await repo.performInstantCount(
        physicalByProductId: {'p1': 90},
        periodDiscountCop: -100,
      );

      expect(snap.periodDiscountCop, 0);
      expect(snap.netMarginCop, snap.grossMarginCop);
    });

    test('sin productos lanza ValidationFailure', () async {
      final fake = FakeFirebaseFirestore();
      final repo = buildRepo(fake);

      expect(
        () => repo.performInstantCount(physicalByProductId: const {}),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
