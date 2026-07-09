import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_1';

  ProductModel testProduct({int stock = 50}) {
    return ProductModel(
      id: 'p1',
      name: 'Agua',
      stockUnits: stock,
      minimumThreshold: 0,
      pricingMode: 'ambient_only',
      sellCold: false,
      salePresentations: [
        SalePresentationModel(
          id: 'six',
          name: 'Sixpack',
          conversionFactor: 6,
          priceColdCop: 12000,
        ),
      ],
      prices: const {'unit_ambiente': 2000},
    );
  }

  PaymentSplit cashSplit({required int amount}) {
    return PaymentSplit(
      financialAccountId: 'acc_cash',
      financialAccountName: 'Caja',
      amountCop: amount,
      paymentMethod: AccountType.cash.value,
      paymentMethodLabel: AccountType.cash.displayName,
    );
  }

  Future<
    ({
      PurchaseFirestoreService purchase,
      FakeFirebaseFirestore fs,
    })
  >
  createContext({int accountBalance = 200_000}) async {
    final fake = FakeFirebaseFirestore();
    await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc('acc_cash')
        .set({
          'user_id': userId,
          'name': 'Caja',
          'account_type': 'cash',
          'current_balance': accountBalance,
          'is_active': true,
        });
    await fake.collection(names.collectionNameProduct).doc('p1').set({
      'name': 'Agua',
      'stockUnits': 50,
      'minimumThreshold': 0,
      'prices': {'unit_ambiente': 2000},
      'cost_per_base_unit_cop': 2000,
    });
    await fake.collection(names.collectionNameSuppliers).doc('sup1').set({
      'id': 'sup1',
      'user_id': userId,
      'name': 'Distribuidora Norte',
      'phone': '',
      'email': '',
      'outstanding_debt_cop': 10_000,
    });
    final firebaseService = FirebaseService(firestore: fake);
    final purchase = PurchaseFirestoreService(
      firebaseService: firebaseService,
      stockMovementService: StockMovementService(),
    );
    return (purchase: purchase, fs: fake);
  }

  RegisterPurchaseParams oneLinePurchaseParams(ProductModel product) {
    final item = CartItemModel(
      product: product,
      unitType: UnitType.unit,
      temperature: Temperature.ambient,
      quantity: 1,
      cost: 30_000,
      salePresentationId: 'six',
      presentationDisplayName: 'Sixpack',
      presentationConversionFactor: 6,
    );
    return RegisterPurchaseParams(
      items: [item],
      paymentSplits: [cashSplit(amount: 30_000)],
      supplierId: 'sup1',
      supplierName: 'Distribuidora Norte',
    );
  }

  group('PurchaseFirestoreService con proveedor (fake Firestore)', () {
    test('registra compra, debita cuenta una vez y suma deuda al proveedor',
        () async {
      final ctx = await createContext(accountBalance: 200_000);
      await ctx.purchase.registerPurchase(
        oneLinePurchaseParams(testProduct()),
        userId: userId,
        userName: 'Tester',
      );

      final acc = await ctx.fs
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc_cash')
          .get();
      expect((acc.data()!['current_balance'] as num).toInt(), 170_000);

      final sup = await ctx.fs
          .collection(names.collectionNameSuppliers)
          .doc('sup1')
          .get();
      expect((sup.data()!['outstanding_debt_cop'] as num).toInt(), 40_000);

      final purchases =
          await ctx.fs.collection(names.collectionNamePurchases).get();
      expect(purchases.docs, hasLength(1));
      final purchaseData = purchases.docs.single.data();
      expect(purchaseData['supplier_id'], 'sup1');
      expect(purchaseData['supplier_name'], 'Distribuidora Norte');
      expect(purchaseData['description'], '1 six Agua');

      final movements = await ctx.fs
          .collection(names.collectionNameSuppliers)
          .doc('sup1')
          .collection(names.collectionNameSupplierBalanceMovements)
          .get();
      expect(movements.docs, hasLength(1));
      final movement = movements.docs.single.data();
      expect(movement['movement_type'], 'new_debt');
      expect(movement['amount_cop'], 30_000);
      expect(movement['purchase_id'], purchases.docs.single.id);
      expect(movement['financial_account_id'], '');

      final prod = await ctx.fs
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect((prod.data()!['stockUnits'] as num).toInt(), 56);
    });

    test('rechaza compra sin proveedor', () async {
      final ctx = await createContext();
      final params = RegisterPurchaseParams(
        items: oneLinePurchaseParams(testProduct()).items,
        paymentSplits: [cashSplit(amount: 30_000)],
        supplierId: '',
        supplierName: '',
      );
      expect(
        () => ctx.purchase.registerPurchase(
          params,
          userId: userId,
          userName: 'Tester',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza proveedor inexistente', () async {
      final ctx = await createContext();
      final params = RegisterPurchaseParams(
        items: oneLinePurchaseParams(testProduct()).items,
        paymentSplits: [cashSplit(amount: 30_000)],
        supplierId: 'missing',
        supplierName: 'Fantasma',
      );
      expect(
        () => ctx.purchase.registerPurchase(
          params,
          userId: userId,
          userName: 'Tester',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
