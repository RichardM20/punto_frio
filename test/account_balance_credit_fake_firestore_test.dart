import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/financial/credit_account_balance_params.dart';
import 'package:punto_frio_donde_angel/data/services/financial/financial_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

/// Pruebas de [FinancialFirestoreService.creditAccountBalance] con Firestore falso.
void main() {
  const userId = 'user_1';

  Future<({FinancialFirestoreService service, FakeFirebaseFirestore firestore})>
  createContext({
    int balance = 10_000,
    bool active = true,
    String? owner,
    String accountType = 'cash',
  }) async {
    final fake = FakeFirebaseFirestore();
    final accounts = fake.collection(names.collectionNameFinancialAccounts);
    await accounts.doc('acc_one').set({
      'user_id': owner ?? userId,
      'name': ' Mi caja ',
      'account_type': accountType,
      'current_balance': balance,
      'is_active': active,
    });
    final firebaseService = FirebaseService(firestore: fake);
    final service = FinancialFirestoreService(firebaseService: firebaseService);
    return (service: service, firestore: fake);
  }

  group('FinancialFirestoreService.creditAccountBalance (fake Firestore)', () {
    test(
      'transacción: incrementa saldo y crea registro con nota',
      () async {
        final ctx = await createContext();
        await ctx.service.creditAccountBalance(
          const CreditAccountBalanceParams(
            accountId: 'acc_one',
            amountCop: 25_000,
            userId: userId,
            performedByName: 'Operador',
            note: '  Retiro ATM  ',
          ),
        );
        final acc = await ctx.firestore
            .collection(names.collectionNameFinancialAccounts)
            .doc('acc_one')
            .get();
        expect((acc.data()!['current_balance'] as num).toInt(), 35_000);

        final credits = await ctx.firestore
            .collection(names.collectionNameAccountBalanceCredits)
            .get();
        expect(credits.docs, hasLength(1));
        final c = credits.docs.single.data();
        expect(c['user_id'], userId);
        expect(c['account_id'], 'acc_one');
        expect(c['amount_cop'], 25_000);
        expect(c['performed_by_name'], 'Operador');
        expect(c['note'], 'Retiro ATM');
        expect(c['account_name'], 'Mi caja');
        expect(c['account_type'], 'cash');
      },
    );

    test('rechaza monto no positivo', () async {
      final ctx = await createContext();
      expect(
        () => ctx.service.creditAccountBalance(
          const CreditAccountBalanceParams(
            accountId: 'acc_one',
            amountCop: 0,
            userId: userId,
            performedByName: 'A',
            note: 'x',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza nota vacía', () async {
      final ctx = await createContext();
      expect(
        () => ctx.service.creditAccountBalance(
          const CreditAccountBalanceParams(
            accountId: 'acc_one',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
            note: '   ',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza nota demasiado larga', () async {
      final ctx = await createContext();
      final longNote = List.filled(kAccountBalanceCreditNoteMaxLength + 1, 'x')
          .join();
      expect(
        () => ctx.service.creditAccountBalance(
          CreditAccountBalanceParams(
            accountId: 'acc_one',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
            note: longNote,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza cuenta inactiva', () async {
      final ctx = await createContext(active: false);
      expect(
        () => ctx.service.creditAccountBalance(
          const CreditAccountBalanceParams(
            accountId: 'acc_one',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
            note: 'motivo',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza cuenta que no pertenece al usuario', () async {
      final ctx = await createContext(owner: 'otro');
      expect(
        () => ctx.service.creditAccountBalance(
          const CreditAccountBalanceParams(
            accountId: 'acc_one',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
            note: 'motivo',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
