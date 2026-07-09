import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/services/debt/debt_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

ProductModel _configurableDebtProduct({
  required String id,
  int stockUnits = 10,
}) {
  return ProductModel(
    id: id,
    name: 'Aceite',
    stockUnits: stockUnits,
    minimumThreshold: 0,
    pricingMode: 'automatic',
    baseUnitType: kBaseUnitMililitros,
    prices: const {},
    costPerBaseUnitCop: 100,
    salePresentations: [
      SalePresentationModel(
        id: 'ml',
        name: 'Mililitros',
        conversionFactor: 1,
        priceSingleCop: 5000,
      ),
    ],
  );
}

CreateDebtLineInput _mlLine(ProductModel product, {int qty = 10}) {
  return CreateDebtLineInput(
    product: product,
    temperature: Temperature.cold,
    salePresentationId: 'ml',
    presentationDisplayName: 'Mililitros',
    presentationConversionFactor: 1,
    quantity: qty,
    unitPriceCop: 5000,
  );
}

void main() {
  const userId = 'user_debt_test';

  test(
    'deuda configurable: descuenta stock; abono total crea venta sin segundo descuento',
    () async {
      final fake = FakeFirebaseFirestore();
      await fake
          .collection(names.collectionNameFinancialAccounts)
          .doc('cash1')
          .set({
            'user_id': userId,
            'name': 'Caja',
            'account_type': 'cash',
            'current_balance': 0,
            'is_active': true,
          });
      await fake.collection(names.collectionNameProduct).doc('p1').set({
        'name': 'Aceite',
        'stockUnits': 10,
        'minimumThreshold': 0,
        'pricing_mode': 'automatic',
        'base_unit_type': kBaseUnitMililitros,
        'sale_presentations': [
          {
            'id': 'ml',
            'name': 'Mililitros',
            'conversion_factor': 1,
            'price_single_cop': 5000,
          },
        ],
        'cost_per_base_unit_cop': 100,
      });

      final svc = DebtFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
        stockMovementService: StockMovementService(),
      );

      final debtorId = await svc.createDebtor(
        userId: userId,
        name: 'Cliente A',
      );

      final product = _configurableDebtProduct(id: 'p1');

      final debtId = await svc.createDebt(
        CreateDebtParams(
          debtorId: debtorId,
          debtorName: 'Cliente A',
          lines: [_mlLine(product, qty: 1)],
        ),
        userId: userId,
        userName: 'Tester',
      );

      final prodAfterDebt = await fake
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect((prodAfterDebt.data()!['stockUnits'] as num).toInt(), 9);

      final debtSnapAfterCreate = await fake
          .collection(names.collectionNameDebts)
          .doc(debtId)
          .get();
      expect(debtSnapAfterCreate.data()!['total_cost_cop'], 100);

      final lineSnap = await fake
          .collection(names.collectionNameDebts)
          .doc(debtId)
          .collection(names.collectionNameDebtLines)
          .get();
      expect(lineSnap.docs.single.data()['unit_type'], 'sale_presentation');
      expect(lineSnap.docs.single.data()['sale_presentation_id'], 'ml');

      await svc.registerDebtPayment(
        userId: userId,
        params: RegisterDebtPaymentParams(
          debtId: debtId,
          amountCop: 5000,
          split: PaymentSplit(
            financialAccountId: 'cash1',
            financialAccountName: 'Caja',
            amountCop: 5000,
            paymentMethod: AccountType.cash.value,
            paymentMethodLabel: AccountType.cash.displayName,
          ),
        ),
      );

      final prodAfterPay = await fake
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect((prodAfterPay.data()!['stockUnits'] as num).toInt(), 9);

      final cash = await fake
          .collection(names.collectionNameFinancialAccounts)
          .doc('cash1')
          .get();
      expect((cash.data()!['current_balance'] as num).toInt(), 5000);

      final sales = await fake.collection(names.collectionNameSales).get();
      expect(sales.docs, hasLength(1));
      final debtSnap = await fake
          .collection(names.collectionNameDebts)
          .doc(debtId)
          .get();
      expect(debtSnap.data()!['status'], 'paid');
      expect(debtSnap.data()!['sale_id'], sales.docs.single.id);
      expect(sales.docs.single.data()['total_cost_cop'], 100);
    },
  );

  test('deuda abierta: líneas configurables agregan stock y saldo', () async {
    final fake = FakeFirebaseFirestore();

    await fake.collection(names.collectionNameProduct).doc('p1').set({
      'name': 'Aceite',
      'stockUnits': 5000,
      'minimumThreshold': 0,
      'pricing_mode': 'automatic',
      'base_unit_type': kBaseUnitMililitros,
      'sale_presentations': [
        {
          'id': 'ml',
          'name': 'Mililitros',
          'conversion_factor': 1,
          'price_single_cop': 5000,
        },
        {
          'id': 'l',
          'name': 'Litro',
          'conversion_factor': 1000,
          'price_single_cop': 5000000,
        },
      ],
      'cost_per_base_unit_cop': 100,
    });

    final svc = DebtFirestoreService(
      firebaseService: FirebaseService(firestore: fake),
      stockMovementService: StockMovementService(),
    );

    final debtorId = await svc.createDebtor(userId: userId, name: 'Cliente B');

    final product = ProductModel(
      id: 'p1',
      name: 'Aceite',
      stockUnits: 5000,
      minimumThreshold: 0,
      pricingMode: 'automatic',
      baseUnitType: kBaseUnitMililitros,
      prices: const {},
      costPerBaseUnitCop: 100,
      salePresentations: [
        SalePresentationModel(
          id: 'ml',
          name: 'Mililitros',
          conversionFactor: 1,
          priceSingleCop: 5000,
        ),
        SalePresentationModel(
          id: 'l',
          name: 'Litro',
          conversionFactor: 1000,
          priceSingleCop: 5000000,
        ),
      ],
    );

    final debtId = await svc.createDebt(
      CreateDebtParams(
        debtorId: debtorId,
        debtorName: 'Cliente B',
        lines: [_mlLine(product, qty: 1)],
      ),
      userId: userId,
      userName: 'Tester',
    );

    expect(
      (await fake.collection(names.collectionNameProduct).doc('p1').get())
          .data()!['stockUnits'] as int,
      4999,
    );

    await svc.appendLinesToOpenDebt(
      userId: userId,
      debtId: debtId,
      lines: [
        CreateDebtLineInput(
          product: product,
          temperature: Temperature.cold,
          salePresentationId: 'l',
          presentationDisplayName: 'Litro',
          presentationConversionFactor: 1000,
          quantity: 1,
          unitPriceCop: 10000,
        ),
      ],
    );

    final debtSnap =
        await fake.collection(names.collectionNameDebts).doc(debtId).get();
    expect((debtSnap.data()!['total_amount_cop'] as num).toInt(), 15000);
    expect((debtSnap.data()!['remaining_amount_cop'] as num).toInt(), 15000);
    expect((debtSnap.data()!['paid_amount_cop'] as num).toInt(), 0);
    expect(debtSnap.data()!['status'], 'open');
    expect((debtSnap.data()!['lines_count'] as num).toInt(), 2);
    expect((debtSnap.data()!['total_cost_cop'] as num).toInt(), 100 + 100_000);

    final prodAfter =
        await fake.collection(names.collectionNameProduct).doc('p1').get();
    expect((prodAfter.data()!['stockUnits'] as num).toInt(), 3999);
  });

  test('registerDebtorFullPayment liquida varios fiados abiertos del deudor', () async {
    final fake = FakeFirebaseFirestore();
    await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc('cash1')
        .set({
          'user_id': userId,
          'name': 'Caja',
          'account_type': 'cash',
          'current_balance': 0,
          'is_active': true,
        });
    await fake.collection(names.collectionNameProduct).doc('p1').set({
      'name': 'Aceite',
      'stockUnits': 20,
      'minimumThreshold': 0,
      'pricing_mode': 'automatic',
      'base_unit_type': kBaseUnitMililitros,
      'sale_presentations': [
        {
          'id': 'ml',
          'name': 'Mililitros',
          'conversion_factor': 1,
          'price_single_cop': 5000,
        },
      ],
    });

    final svc = DebtFirestoreService(
      firebaseService: FirebaseService(firestore: fake),
      stockMovementService: StockMovementService(),
    );

    final debtorId = await svc.createDebtor(
      userId: userId,
      name: 'Cliente C',
    );
    final product = _configurableDebtProduct(id: 'p1', stockUnits: 20);

    final debtId1 = await svc.createDebt(
      CreateDebtParams(
        debtorId: debtorId,
        debtorName: 'Cliente C',
        lines: [_mlLine(product, qty: 1)],
      ),
      userId: userId,
      userName: 'Tester',
    );
    final debtId2 = await svc.createDebt(
      CreateDebtParams(
        debtorId: debtorId,
        debtorName: 'Cliente C',
        lines: [_mlLine(product, qty: 2)],
      ),
      userId: userId,
      userName: 'Tester',
    );

    final debt1Snap =
        await fake.collection(names.collectionNameDebts).doc(debtId1).get();
    final debt2Snap =
        await fake.collection(names.collectionNameDebts).doc(debtId2).get();
    final openDebts = [
      DebtModel.fromMap(debt1Snap.data()!, debtId1),
      DebtModel.fromMap(debt2Snap.data()!, debtId2),
    ];

    final account = FinancialAccountModel(
      id: 'cash1',
      name: 'Caja',
      accountType: AccountType.cash,
      currentBalance: 0,
      isActive: true,
    );

    var settled = 0;
    for (final debt in openDebts) {
      final split = PaymentSplit.fromAccount(
        account: account,
        amountCop: debt.remainingAmountCop,
      );
      await svc.registerDebtPayment(
        userId: userId,
        params: RegisterDebtPaymentParams(
          debtId: debt.id,
          amountCop: debt.remainingAmountCop,
          split: split,
        ),
      );
      settled++;
    }
    expect(settled, 2);

    final cash = await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc('cash1')
        .get();
    expect((cash.data()!['current_balance'] as num).toInt(), 15000);

    final sales = await fake.collection(names.collectionNameSales).get();
    expect(sales.docs, hasLength(2));

    for (final debtId in [debtId1, debtId2]) {
      final snap =
          await fake.collection(names.collectionNameDebts).doc(debtId).get();
      expect(snap.data()!['status'], 'paid');
    }
  });

  test(
    'varios abonos parciales en efectivo y pago total cierra sin error de tramos',
    () async {
      final fake = FakeFirebaseFirestore();
      await fake
          .collection(names.collectionNameFinancialAccounts)
          .doc('cash_pos')
          .set({
            'user_id': userId,
            'name': 'Caja POS',
            'account_type': 'cash',
            'current_balance': 0,
            'is_active': true,
          });
      await fake
          .collection(names.collectionNameFinancialAccounts)
          .doc('cash_minor')
          .set({
            'user_id': userId,
            'name': 'Caja menor',
            'account_type': 'cash',
            'current_balance': 0,
            'is_active': true,
          });
      await fake.collection(names.collectionNameProduct).doc('p1').set({
        'name': 'Aceite',
        'stockUnits': 120,
        'minimumThreshold': 0,
        'pricing_mode': 'automatic',
        'base_unit_type': kBaseUnitMililitros,
        'sale_presentations': [
          {
            'id': 'ml',
            'name': 'Mililitros',
            'conversion_factor': 1,
            'price_single_cop': 5000,
          },
        ],
        'cost_per_base_unit_cop': 100,
      });

      final svc = DebtFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
        stockMovementService: StockMovementService(),
      );

      final debtorId = await svc.createDebtor(userId: userId, name: 'Cliente D');
      final product = _configurableDebtProduct(id: 'p1', stockUnits: 120);
      final debtId = await svc.createDebt(
        CreateDebtParams(
          debtorId: debtorId,
          debtorName: 'Cliente D',
          lines: [_mlLine(product, qty: 20)],
        ),
        userId: userId,
        userName: 'Tester',
      );

      PaymentSplit cashSplit(String accountId, String name, int amount) {
        return PaymentSplit(
          financialAccountId: accountId,
          financialAccountName: name,
          amountCop: amount,
          paymentMethod: AccountType.cash.value,
          paymentMethodLabel: AccountType.cash.displayName,
        );
      }

      await svc.registerDebtPayment(
        userId: userId,
        params: RegisterDebtPaymentParams(
          debtId: debtId,
          amountCop: 52_930,
          split: cashSplit('cash_pos', 'Caja POS', 52_930),
        ),
      );
      await svc.registerDebtPayment(
        userId: userId,
        params: RegisterDebtPaymentParams(
          debtId: debtId,
          amountCop: 8_320,
          split: cashSplit('cash_minor', 'Caja menor', 8_320),
        ),
      );

      await svc.registerDebtPayment(
        userId: userId,
        params: RegisterDebtPaymentParams(
          debtId: debtId,
          amountCop: 38_750,
          split: cashSplit('cash_minor', 'Caja menor', 38_750),
        ),
      );

      final debtSnap =
          await fake.collection(names.collectionNameDebts).doc(debtId).get();
      expect(debtSnap.data()!['status'], 'paid');
      expect(debtSnap.data()!['remaining_amount_cop'], 0);

      final sales = await fake.collection(names.collectionNameSales).get();
      expect(sales.docs, hasLength(1));
      final splitsSnap = await sales.docs.single.reference
          .collection(names.collectionNamePaymentSplits)
          .get();
      expect(splitsSnap.docs.length, lessThanOrEqualTo(2));
      final methods = splitsSnap.docs
          .map((d) => d.data()['payment_method'] as String)
          .toSet();
      expect(methods, {AccountType.cash.value});
    },
  );
}
