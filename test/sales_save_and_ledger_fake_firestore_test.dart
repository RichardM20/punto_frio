import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;
import 'package:punto_frio_donde_angel/data/services/sales/sales_firestore_service.dart';

void main() {
  const userId = 'user_1';

  ProductModel testProduct({int stock = 100}) {
    return ProductModel(
      id: 'p1',
      name: 'Cerveza Test',
      stockUnits: stock,
      minimumThreshold: 0,
      pricingMode: 'cold_only',
      sellCold: true,
      salePresentations: [
        SalePresentationModel(
          id: 'unidad',
          name: 'Unidad',
          conversionFactor: 1,
          priceColdCop: 3000,
        ),
      ],
      prices: const {'unit_fria': 3000},
      costPerBaseUnitCop: 800,
    );
  }

  PaymentSplit cashSplit({required String accountId, int amount = 3000}) {
    return PaymentSplit(
      financialAccountId: accountId,
      financialAccountName: 'Caja',
      amountCop: amount,
      paymentMethod: AccountType.cash.value,
      paymentMethodLabel: AccountType.cash.displayName,
    );
  }

  Future<({SalesFirestoreService sales, FakeFirebaseFirestore fs})>
  createContext() async {
    final fake = FakeFirebaseFirestore();
    await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc('acc_cash')
        .set({
          'user_id': userId,
          'name': 'Caja',
          'account_type': 'cash',
          'current_balance': 0,
          'is_active': true,
        });
    await fake.collection(names.collectionNameProduct).doc('p1').set({
      'name': 'Cerveza Test',
      'stockUnits': 100,
      'minimumThreshold': 0,
      'prices': {'unit_fria': 3000},
      'cost_per_base_unit_cop': 800,
    });
    final firebaseService = FirebaseService(firestore: fake);
    final sales = SalesFirestoreService(
      firebaseService: firebaseService,
      stockMovementService: StockMovementService(),
    );
    return (sales: sales, fs: fake);
  }

  SaveSaleParams oneLineSaleParams(ProductModel product) {
    final item = CartItemModel(
      product: product,
      unitType: UnitType.unit,
      temperature: Temperature.cold,
      quantity: 1,
      salePresentationId: 'unidad',
      presentationDisplayName: 'Unidad',
      presentationConversionFactor: 1,
      unitPriceCop: 3000,
    );
    return SaveSaleParams(
      items: [item],
      subtotalBeforeDiscount: item.subtotal,
      discountAmount: 0,
      total: item.subtotal,
      userId: userId,
      userName: 'Tester',
      paymentSplits: [cashSplit(accountId: 'acc_cash', amount: item.subtotal)],
    );
  }

  group('SalesFirestoreService (fake Firestore)', () {
    test('saveSale descuenta stock y acredita cuenta', () async {
      final ctx = await createContext();
      final product = testProduct(stock: 100);
      await ctx.sales.saveSale(oneLineSaleParams(product));

      final prod = await ctx.fs
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect((prod.data()!['stockUnits'] as num).toInt(), 99);

      final acc = await ctx.fs
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc_cash')
          .get();
      expect((acc.data()!['current_balance'] as num).toInt(), 3000);

      final sales = await ctx.fs.collection(names.collectionNameSales).get();
      expect(sales.docs, hasLength(1));

      final saleDoc = sales.docs.single.data();
      expect(saleDoc['description'], contains('und'));
      expect(saleDoc['description'], contains('Cerveza Test'));
      expect(saleDoc['total_cost_cop'], 800);
    });

    test('recordSaleLedgerOnly no descuenta stock ni toca cuenta', () async {
      final ctx = await createContext();
      final product = testProduct(stock: 100);
      await ctx.sales.recordSaleLedgerOnly(oneLineSaleParams(product));

      final prod = await ctx.fs
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect((prod.data()!['stockUnits'] as num).toInt(), 100);

      final acc = await ctx.fs
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc_cash')
          .get();
      expect((acc.data()!['current_balance'] as num).toInt(), 0);

      final sales = await ctx.fs.collection(names.collectionNameSales).get();
      expect(sales.docs, hasLength(1));
      final splits = await sales.docs.single.reference
          .collection(names.collectionNamePaymentSplits)
          .get();
      expect(splits.docs, hasLength(1));
    });
  });
}
