import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';
import 'package:punto_frio_donde_angel/data/models/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/create_debt_line_input.dart';
import 'package:punto_frio_donde_angel/data/models/create_debt_params.dart';
import 'package:punto_frio_donde_angel/data/models/payment_split.dart';
import 'package:punto_frio_donde_angel/data/models/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/register_debt_payment_params.dart';
import 'package:punto_frio_donde_angel/data/models/temperature.dart';
import 'package:punto_frio_donde_angel/data/services/debt_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_debt_test';

  test(
    'deuda: descuenta stock una vez; abono total crea venta sin segundo descuento',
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
        'name': 'Prod',
        'stockUnits': 10,
        'minimumThreshold': 0,
        'prices': {'unit_fria': 2000},
      });

      final svc = DebtFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
        stockMovementService: StockMovementService(),
      );

      final debtorId = await svc.createDebtor(
        userId: userId,
        name: 'Cliente A',
      );

      final product = ProductModel(
        id: 'p1',
        name: 'Prod',
        stockUnits: 10,
        minimumThreshold: 0,
        prices: const {'unit_fria': 2000},
      );

      final debtId = await svc.createDebt(
        CreateDebtParams(
          debtorId: debtorId,
          debtorName: 'Cliente A',
          lines: [
            CreateDebtLineInput(
              product: product,
              unitType: UnitType.unit,
              temperature: Temperature.cold,
              quantity: 1,
              unitPriceCop: 5000,
            ),
          ],
        ),
        userId: userId,
        userName: 'Tester',
      );

      final prodAfterDebt = await fake
          .collection(names.collectionNameProduct)
          .doc('p1')
          .get();
      expect((prodAfterDebt.data()!['stockUnits'] as num).toInt(), 9);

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
    },
  );

  test('deuda abierta: se pueden sumar líneas y se actualiza saldo sin abono extra', () async {
    final fake = FakeFirebaseFirestore();

    await fake.collection(names.collectionNameProduct).doc('p1').set({
      'name': 'Prod',
      'stockUnits': 24,
      'minimumThreshold': 0,
      'prices': {'unit_ambiente': 2000},
    });

    final svc = DebtFirestoreService(
      firebaseService: FirebaseService(firestore: fake),
      stockMovementService: StockMovementService(),
    );

    final debtorId = await svc.createDebtor(userId: userId, name: 'Cliente B');

    final product = ProductModel(
      id: 'p1',
      name: 'Prod',
      stockUnits: 24,
      minimumThreshold: 0,
      prices: const {'unit_ambiente': 2000},
    );

    final debtId = await svc.createDebt(
      CreateDebtParams(
        debtorId: debtorId,
        debtorName: 'Cliente B',
        lines: [
          CreateDebtLineInput(
            product: product,
            unitType: UnitType.unit,
            temperature: Temperature.ambient,
            quantity: 1,
            unitPriceCop: 3000,
          ),
        ],
      ),
      userId: userId,
      userName: 'Tester',
    );

    expect((await fake.collection(names.collectionNameProduct).doc('p1').get())
        .data()!['stockUnits'] as int, 23);

    await svc.appendLinesToOpenDebt(
      userId: userId,
      debtId: debtId,
      lines: [
        CreateDebtLineInput(
          product: product,
          unitType: UnitType.sixpack,
          temperature: Temperature.ambient,
          quantity: 1,
          unitPriceCop: 10000,
        ),
      ],
    );

    final debtSnap =
        await fake.collection(names.collectionNameDebts).doc(debtId).get();
    expect((debtSnap.data()!['total_amount_cop'] as num).toInt(), 13000);
    expect((debtSnap.data()!['remaining_amount_cop'] as num).toInt(), 13000);
    expect((debtSnap.data()!['paid_amount_cop'] as num).toInt(), 0);
    expect(debtSnap.data()!['status'], 'open');
    expect((debtSnap.data()!['lines_count'] as num).toInt(), 2);

    // Tras sixpack x1 aún quedan 24 - 1 - 6 = 17 unidades.
    final prodAfter =
        await fake.collection(names.collectionNameProduct).doc('p1').get();
    expect((prodAfter.data()!['stockUnits'] as num).toInt(), 17);
  });
}
