import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/mappers/configurable_product_mapper.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/repositories/inventory/producto_repository.dart';
import 'package:punto_frio_donde_angel/data/repositories/inventory_period/inventory_period_repository.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;
import 'package:punto_frio_donde_angel/data/services/inventory/product_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/inventory_period/inventory_period_firestore_service.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/controllers/inventory_period_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory_period/pages/inventory_period_product_count_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const userId = 'owner_count_1';

  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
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
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> seedProduct(
    FakeFirebaseFirestore fake, {
    required String id,
    required String name,
    required int stock,
  }) async {
    final product = ConfigurableProductMapper.fromConfigureDraft(
      productId: null,
      name: name,
      costReferenceTemplateId: 'unidad',
      costReferenceInputCop: 2000,
      description: '',
      categoryId: 'bebidas',
      categoryOtherLabel: null,
      baseUnitType: kBaseUnitUnidad,
      sellCold: false,
      sellAmbient: false,
      pricingUiMode: ProductPricingUiMode.single,
      costPerBaseUnitCop: 2000,
      unitsPerBox: 24,
      presentations: [
        SalePresentationModel(
          id: 'pres_$id',
          name: 'Unidad',
          conversionFactor: 1,
          priceSingleCop: 3500,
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

  Future<FakeFirebaseFirestore> pumpCountPage(
    WidgetTester tester, {
    required int stock,
  }) async {
    // Fuerza layout ancho (bodyWeb con descuento inline y botón guardar único).
    // Debe restablecerse dentro del cuerpo del test (ver resetPlatform).
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final fake = FakeFirebaseFirestore();
    await seedProduct(fake, id: 'p1', name: 'Aguila', stock: stock);

    final fb = FirebaseService(firestore: fake);
    final productRepo = ProductRepository(
      productService: ProductFirestoreService(firebaseService: fb),
      userSessionStorage: UserSessionStorageService.instance,
    );
    final invRepo = InventoryPeriodRepository(
      periodService: InventoryPeriodFirestoreService(firebaseService: fb),
      productRepository: productRepo,
      userSessionStorage: UserSessionStorageService.instance,
    );
    Get.put(
      InventoryPeriodController(
        repository: invRepo,
        productRepository: productRepo,
      ),
    );

    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    Get.to(() => const InventoryPeriodProductCountPage()),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return fake;
  }

  EditableText physicalField(WidgetTester tester) {
    return tester.widget<EditableText>(
      find.descendant(
        of: find.byType(CompactNumericField),
        matching: find.byType(EditableText),
      ),
    );
  }

  Future<Map<String, dynamic>> productData(
    FakeFirebaseFirestore fake,
    String id,
  ) async {
    final doc = await fake.collection(names.collectionNameProduct).doc(id).get();
    return doc.data()!;
  }

  Future<Map<String, dynamic>> singlePeriod(FakeFirebaseFirestore fake) async {
    final snap = await fake.collection(names.collectionNameInventoryPeriods).get();
    return snap.docs.single.data();
  }

  group('InventoryPeriodProductCountPage', () {
    testWidgets('prellena el conteo físico con el stock actual', (tester) async {
      try {
        await pumpCountPage(tester, stock: 100);

        expect(physicalField(tester).controller.text, '100');
        expect(find.text('100 u.'), findsOneWidget); // "Inventario actual"
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('guardar sin cambios conserva el stock y crea arqueo cerrado', (
      tester,
    ) async {
      try {
        final fake = await pumpCountPage(tester, stock: 100);

        await tester.tap(find.text('Guardar arqueo'));
        await tester.pumpAndSettle();

        expect((await productData(fake, 'p1'))['stockUnits'], 100);
        final period = await singlePeriod(fake);
        expect(period['is_instant_count'], true);
        expect(period['status'], 'closed');
        // El arqueo generó el resumen activo (dispara el cierre de la pantalla).
        expect(
          Get.find<InventoryPeriodController>().activeSnapshot.value,
          isNotNull,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('campo vacío cuenta como 0 y deja el stock en 0', (tester) async {
      try {
        final fake = await pumpCountPage(tester, stock: 100);

        await tester.enterText(find.byType(CompactNumericField), '');
        await tester.pump();

        await tester.tap(find.text('Guardar arqueo'));
        await tester.pumpAndSettle();

        expect((await productData(fake, 'p1'))['stockUnits'], 0);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('conteo físico menor actualiza el stock al valor ingresado', (
      tester,
    ) async {
      try {
        final fake = await pumpCountPage(tester, stock: 100);

        await tester.enterText(find.byType(CompactNumericField), '80');
        await tester.pump();

        await tester.tap(find.text('Guardar arqueo'));
        await tester.pumpAndSettle();

        expect((await productData(fake, 'p1'))['stockUnits'], 80);
        final period = await singlePeriod(fake);
        expect(period['total_inferred_sold_units'], 20);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('descuento del periodo se persiste y reduce el margen neto', (
      tester,
    ) async {
      try {
        final fake = await pumpCountPage(tester, stock: 100);

        await tester.enterText(find.byType(CompactNumericField), '90');
        await tester.enterText(find.byType(PriceInputField), '5000');
        await tester.pump();

        await tester.tap(find.text('Guardar arqueo'));
        await tester.pumpAndSettle();

        final period = await singlePeriod(fake);
        expect(period['period_discount_cop'], 5000);
        expect(
          (period['net_margin_cop'] as num).toInt(),
          (period['gross_margin_cop'] as num).toInt() - 5000,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
