import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/close_inventory_period_params.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_line_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/inventory_period_status.dart';
import 'package:punto_frio_donde_angel/data/models/inventory_period/open_inventory_period_params.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;
import 'package:punto_frio_donde_angel/data/services/inventory_period/inventory_period_firestore_service.dart';

void main() {
  const userId = 'owner_1';

  group('inventory period fake Firestore', () {
    test('openPeriod crea documento open y líneas', () async {
      final fake = FakeFirebaseFirestore();
      final service = InventoryPeriodFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
      );
      final id = await service.openPeriod(
        params: const OpenInventoryPeriodParams(
          userId: userId,
          openedByName: 'Dueño',
          openingUnitsByProductId: {'p1': 100, 'p2': 50},
        ),
        productNamesById: {'p1': 'A', 'p2': 'B'},
      );

      final doc = await fake
          .collection(names.collectionNameInventoryPeriods)
          .doc(id)
          .get();
      expect(doc.data()!['status'], InventoryPeriodStatus.open.value);

      final lines = await fake
          .collection(names.collectionNameInventoryPeriods)
          .doc(id)
          .collection(names.collectionNameInventoryPeriodLines)
          .get();
      expect(lines.docs, hasLength(2));
    });

    test('no permite dos periodos abiertos', () async {
      final fake = FakeFirebaseFirestore();
      final service = InventoryPeriodFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
      );
      await service.openPeriod(
        params: const OpenInventoryPeriodParams(
          userId: userId,
          openedByName: 'Dueño',
          openingUnitsByProductId: {'p1': 10},
        ),
        productNamesById: {'p1': 'A'},
      );

      expect(
        () => service.openPeriod(
          params: const OpenInventoryPeriodParams(
            userId: userId,
            openedByName: 'Dueño',
            openingUnitsByProductId: {'p1': 20},
          ),
          productNamesById: {'p1': 'A'},
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('closePeriod marca status closed', () async {
      final fake = FakeFirebaseFirestore();
      final service = InventoryPeriodFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
      );
      final id = await service.openPeriod(
        params: const OpenInventoryPeriodParams(
          userId: userId,
          openedByName: 'Dueño',
          openingUnitsByProductId: {'p1': 10},
        ),
        productNamesById: {'p1': 'A'},
      );

      await service.closePeriod(
        CloseInventoryPeriodParams(
          periodId: id,
          userId: userId,
          closedByName: 'Dueño',
          periodDiscountCop: 1000,
          lines: const [
            InventoryPeriodLineModel(
              productId: 'p1',
              productName: 'A',
              openingUnits: 10,
              closingUnits: 5,
              purchasedUnits: 0,
              inferredSoldUnits: 5,
              referenceSalePricePerUnitCop: 2000,
              referenceCostPerUnitCop: 1000,
              inferredRevenueCop: 10_000,
              inferredCmvCop: 5000,
              inferredMarginCop: 5000,
              hasCountAnomaly: false,
              missingSalePrice: false,
            ),
          ],
          totalInferredRevenueCop: 20_000,
          totalInferredCmvCop: 10_000,
          grossMarginCop: 10_000,
          netMarginCop: 9000,
          totalInferredSoldUnits: 5,
          purchaseCount: 1,
          purchasesTotalCostCop: 5000,
          daysInPeriod: 3,
          anomalyProductCount: 0,
        ),
      );

      final snap = await fake
          .collection(names.collectionNameInventoryPeriods)
          .doc(id)
          .get();
      expect(snap.data()!['status'], InventoryPeriodStatus.closed.value);
      expect(snap.data()!['net_margin_cop'], 9000);
    });

    test('saveInstantCount crea arqueo cerrado y actualiza stockUnits', () async {
      final fake = FakeFirebaseFirestore();
      await fake
          .collection(names.collectionNameProduct)
          .doc('p1')
          .set({'user_id': userId, 'name': 'A', 'stockUnits': 100});

      final service = InventoryPeriodFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
      );

      final id = await service.saveInstantCount(
        userId: userId,
        performedByName: 'Dueño',
        lines: const [
          InventoryPeriodLineModel(
            productId: 'p1',
            productName: 'A',
            openingUnits: 100,
            closingUnits: 90,
            purchasedUnits: 0,
            inferredSoldUnits: 10,
            referenceSalePricePerUnitCop: 2000,
            referenceCostPerUnitCop: 1000,
            inferredRevenueCop: 20_000,
            inferredCmvCop: 10_000,
            inferredMarginCop: 10_000,
            hasCountAnomaly: false,
            missingSalePrice: false,
          ),
        ],
        newStockByProductId: const {'p1': 90},
        periodDiscountCop: 0,
        totalInferredRevenueCop: 20_000,
        totalInferredCmvCop: 10_000,
        grossMarginCop: 10_000,
        netMarginCop: 10_000,
        totalInferredSoldUnits: 10,
        anomalyProductCount: 0,
      );

      final period = await fake
          .collection(names.collectionNameInventoryPeriods)
          .doc(id)
          .get();
      expect(period.data()!['status'], InventoryPeriodStatus.closed.value);
      expect(period.data()!['is_instant_count'], true);

      final product = await fake
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect(product.data()!['stockUnits'], 90);
    });
  });
}
