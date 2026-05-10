import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_category.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/register_operational_expense_params.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;
import 'package:punto_frio_donde_angel/data/services/operational_expenses/operational_expense_firestore_service.dart';

/// Pruebas de [OperationalExpenseFirestoreService.registerOperationalExpense]
/// con Firestore falso (transacción gasto + saldo).
void main() {
  const userId = 'user_1';

  Future<({OperationalExpenseFirestoreService svc, FakeFirebaseFirestore fs})>
  createContext({
    int balance = 100_000,
    bool active = true,
    String? owner,
  }) async {
    final fake = FakeFirebaseFirestore();
    await fake.collection(names.collectionNameFinancialAccounts).doc('acc1').set({
      'user_id': owner ?? userId,
      'name': 'Caja',
      'account_type': 'cash',
      'current_balance': balance,
      'is_active': active,
    });
    final fb = FirebaseService(firestore: fake);
    final svc = OperationalExpenseFirestoreService(firebaseService: fb);
    return (svc: svc, fs: fake);
  }

  group('OperationalExpenseFirestoreService.registerOperationalExpense', () {
    test('transacción: crea gasto y decrementa saldo', () async {
      final c = await createContext();
      final id = await c.svc.registerOperationalExpense(
        userId: userId,
        params: RegisterOperationalExpenseParams(
          description: 'Hielo',
          amountCop: 15_000,
          category: OperationalExpenseCategory.suppliesDisposable,
          financialAccountId: 'acc1',
          expenseDate: _d2026,
        ),
      );
      expect(id, isNotEmpty);

      final acc = await c.fs
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc1')
          .get();
      expect((acc.data()!['current_balance'] as num).toInt(), 85_000);

      final snap = await c.fs
          .collection(names.collectionNameOperationalExpenses)
          .doc(id)
          .get();
      expect(snap.exists, isTrue);
      final d = snap.data()!;
      expect(d['user_id'], userId);
      expect(d['description'], 'Hielo');
      expect(d['amount_cop'], 15_000);
      expect(
        d['category'],
        OperationalExpenseCategory.suppliesDisposable.firestoreValue,
      );
      expect(d['financial_account_id'], 'acc1');
      expect(d['financial_account_name'], 'Caja');
      expect(d['status'], 'active');
      expect(d['expense_date'], isA<Timestamp>());
    });

    test('rechaza saldo insuficiente', () async {
      final c = await createContext(balance: 100);
      expect(
        () => c.svc.registerOperationalExpense(
          userId: userId,
          params: RegisterOperationalExpenseParams(
            description: 'x',
            amountCop: 500,
            category: OperationalExpenseCategory.other,
            financialAccountId: 'acc1',
            expenseDate: _d2026,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza cuenta inactiva', () async {
      final c = await createContext(active: false);
      expect(
        () => c.svc.registerOperationalExpense(
          userId: userId,
          params: RegisterOperationalExpenseParams(
            description: 'x',
            amountCop: 10,
            category: OperationalExpenseCategory.transport,
            financialAccountId: 'acc1',
            expenseDate: _d2026,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza monto cero', () async {
      final c = await createContext();
      expect(
        () => c.svc.registerOperationalExpense(
          userId: userId,
          params: RegisterOperationalExpenseParams(
            description: 'x',
            amountCop: 0,
            category: OperationalExpenseCategory.transport,
            financialAccountId: 'acc1',
            expenseDate: _d2026,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza descripción vacía', () async {
      final c = await createContext();
      expect(
        () => c.svc.registerOperationalExpense(
          userId: userId,
          params: RegisterOperationalExpenseParams(
            description: '   ',
            amountCop: 10,
            category: OperationalExpenseCategory.transport,
            financialAccountId: 'acc1',
            expenseDate: _d2026,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}

final DateTime _d2026 = DateTime(2026, 1, 10);
