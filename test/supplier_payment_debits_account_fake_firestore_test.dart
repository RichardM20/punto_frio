import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Pago a proveedor: mismo documento de movimiento + débito en cuenta (Firestore falso).
void main() {
  const userId = 'u1';

  Future<({OperationalExpenseFirestoreService svc, FakeFirebaseFirestore fs})>
  createContext({int accountBalance = 100_000}) async {
    final fake = FakeFirebaseFirestore();
    await fake.collection(collectionNameFinancialAccounts).doc('acc').set({
      'user_id': userId,
      'name': 'Caja',
      'account_type': 'cash',
      'current_balance': accountBalance,
      'is_active': true,
    });
    await fake.collection(collectionNameSuppliers).doc('sup1').set({
      'user_id': userId,
      'name': 'Proveedor',
      'phone': '',
      'email': '',
    });
    final fb = FirebaseService(firestore: fake);
    final svc = OperationalExpenseFirestoreService(firebaseService: fb);
    return (svc: svc, fs: fake);
  }

  test(
    'pago descuenta cuenta y persiste movimiento sin campos de saldo legacy',
    () async {
      final c = await createContext();
      await c.svc.registerSupplierMovement(
        userId: userId,
        params: RegisterSupplierMovementParams(
          supplierId: 'sup1',
          amountCop: 20_000,
          note: 'Pago parcial',
          movementType: SupplierMovementType.payment,
          financialAccountId: 'acc',
        ),
      );
      final acc = await c.fs
          .collection(collectionNameFinancialAccounts)
          .doc('acc')
          .get();
      expect((acc.data()!['current_balance'] as num).toInt(), 80_000);
      final movements = await c.fs
          .collection(collectionNameSuppliers)
          .doc('sup1')
          .collection(collectionNameSupplierBalanceMovements)
          .get();
      expect(movements.docs, hasLength(1));
      final m = movements.docs.single.data();
      expect(m['financial_account_id'], 'acc');
      expect(m['financial_account_name'], 'Caja');
      expect(m['amount_cop'], 20_000);
      expect(m.containsKey('balance_before_cop'), isFalse);
      expect(m.containsKey('balance_after_cop'), isFalse);
    },
  );

  test('rechaza pago sin cuenta', () async {
    final c = await createContext();
    expect(
      () => c.svc.registerSupplierMovement(
        userId: userId,
        params: RegisterSupplierMovementParams(
          supplierId: 'sup1',
          amountCop: 1,
          note: 'x',
          movementType: SupplierMovementType.payment,
          financialAccountId: '',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('rechaza saldo insuficiente en cuenta', () async {
    final c = await createContext(accountBalance: 100);
    expect(
      () => c.svc.registerSupplierMovement(
        userId: userId,
        params: RegisterSupplierMovementParams(
          supplierId: 'sup1',
          amountCop: 500,
          note: 'x',
          movementType: SupplierMovementType.payment,
          financialAccountId: 'acc',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('agregar deuda suma outstanding_debt_cop sin debitar cuenta', () async {
    final c = await createContext();
    await c.svc.registerSupplierMovement(
      userId: userId,
      params: RegisterSupplierMovementParams(
        supplierId: 'sup1',
        amountCop: 15_000,
        note: 'Compra a crédito',
        movementType: SupplierMovementType.newDebt,
        financialAccountId: '',
      ),
    );
    final sup = await c.fs
        .collection(collectionNameSuppliers)
        .doc('sup1')
        .get();
    expect((sup.data()!['outstanding_debt_cop'] as num).toInt(), 15_000);
    final acc = await c.fs
        .collection(collectionNameFinancialAccounts)
        .doc('acc')
        .get();
    expect((acc.data()!['current_balance'] as num).toInt(), 100_000);
    final movements = await c.fs
        .collection(collectionNameSuppliers)
        .doc('sup1')
        .collection(collectionNameSupplierBalanceMovements)
        .get();
    final m = movements.docs.single.data();
    expect(m['financial_account_id'], '');
    expect(m['financial_account_name'], '');
  });

  test('pago reduce outstanding_debt_cop sin volver negativo', () async {
    final c = await createContext();
    await c.fs.collection(collectionNameSuppliers).doc('sup1').update({
      'outstanding_debt_cop': 20_000,
    });
    await c.svc.registerSupplierMovement(
      userId: userId,
      params: RegisterSupplierMovementParams(
        supplierId: 'sup1',
        amountCop: 25_000,
        note: 'Abono mayor a deuda',
        movementType: SupplierMovementType.payment,
        financialAccountId: 'acc',
      ),
    );
    final sup = await c.fs
        .collection(collectionNameSuppliers)
        .doc('sup1')
        .get();
    expect((sup.data()!['outstanding_debt_cop'] as num).toInt(), 0);
  });
}
