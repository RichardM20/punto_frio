import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/financial/transfer_balance_params.dart';
import 'package:punto_frio_donde_angel/data/services/financial/financial_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

/// Pruebas de [FinancialFirestoreService.transferBalance] con Firestore falso
/// (sin red ni emulador); criterios de producto en `PROJECT_CONTEXT.md`.
void main() {
  const userId = 'user_1';

  Future<({FinancialFirestoreService service, FakeFirebaseFirestore firestore})>
  createContext({
    int fromBalance = 100_000,
    int toBalance = 0,
    bool fromActive = true,
    bool toActive = true,
    String? fromOwner,
    String? toOwner,
  }) async {
    final fake = FakeFirebaseFirestore();
    final accounts = fake.collection(names.collectionNameFinancialAccounts);
    await accounts.doc('acc_from').set({
      'user_id': fromOwner ?? userId,
      'name': ' Caja origen ',
      'account_type': 'cash',
      'current_balance': fromBalance,
      'is_active': fromActive,
    });
    await accounts.doc('acc_to').set({
      'user_id': toOwner ?? userId,
      'name': 'Banco destino',
      'account_type': 'bank',
      'current_balance': toBalance,
      'is_active': toActive,
    });
    final firebaseService = FirebaseService(firestore: fake);
    final service = FinancialFirestoreService(firebaseService: firebaseService);
    return (service: service, firestore: fake);
  }

  group('FinancialFirestoreService.transferBalance (fake Firestore)', () {
    test(
      'transacción: decrementa origen, incrementa destino y crea registro',
      () async {
        final ctx = await createContext();
        await ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 30_000,
            userId: userId,
            performedByName: 'Operador',
            note: '  retiro  ',
          ),
        );
        final from = await ctx.firestore
            .collection(names.collectionNameFinancialAccounts)
            .doc('acc_from')
            .get();
        final to = await ctx.firestore
            .collection(names.collectionNameFinancialAccounts)
            .doc('acc_to')
            .get();
        expect((from.data()!['current_balance'] as num).toInt(), 70_000);
        expect((to.data()!['current_balance'] as num).toInt(), 30_000);

        final transfers = await ctx.firestore
            .collection(names.collectionNameBalanceTransfers)
            .get();
        expect(transfers.docs, hasLength(1));
        final t = transfers.docs.single.data();
        expect(t['user_id'], userId);
        expect(t['from_account_id'], 'acc_from');
        expect(t['to_account_id'], 'acc_to');
        expect(t['amount_cop'], 30_000);
        expect(t['performed_by_name'], 'Operador');
        expect(t['note'], 'retiro');
        expect(t['from_account_name'], 'Caja origen');
        expect(t['to_account_name'], 'Banco destino');
      },
    );

    test('rechaza origen igual a destino', () async {
      final ctx = await createContext();
      expect(
        () => ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_from',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza monto no positivo', () async {
      final ctx = await createContext();
      expect(
        () => ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 0,
            userId: userId,
            performedByName: 'A',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza nombre vacío', () async {
      final ctx = await createContext();
      expect(
        () => ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 1,
            userId: userId,
            performedByName: '   ',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza nombre demasiado largo', () async {
      final ctx = await createContext();
      final long = List.filled(
        kBalanceTransferPerformedByNameMaxLength + 1,
        'x',
      ).join();
      expect(
        () => ctx.service.transferBalance(
          TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 1,
            userId: userId,
            performedByName: long,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza saldo insuficiente', () async {
      final ctx = await createContext(fromBalance: 100);
      expect(
        () => ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 500,
            userId: userId,
            performedByName: 'A',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza cuenta origen inactiva', () async {
      final ctx = await createContext(fromActive: false);
      expect(
        () => ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza cuenta que no pertenece al usuario', () async {
      final ctx = await createContext(fromOwner: 'otro');
      expect(
        () => ctx.service.transferBalance(
          const TransferBalanceParams(
            fromAccountId: 'acc_from',
            toAccountId: 'acc_to',
            amountCop: 1,
            userId: userId,
            performedByName: 'A',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
