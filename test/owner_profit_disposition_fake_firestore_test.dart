import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/owner_profit_calendar_month_utils.dart';
import 'package:punto_frio_donde_angel/data/models/financial/owner_profit_disposition_status.dart';
import 'package:punto_frio_donde_angel/data/models/financial/record_owner_profit_reinvest_params.dart';
import 'package:punto_frio_donde_angel/data/models/financial/record_owner_profit_withdrawal_params.dart';
import 'package:punto_frio_donde_angel/data/services/financial/financial_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_1';
  const monthKey = '2026-05';
  const suggested = 60_000;

  RecordOwnerProfitWithdrawalParams withdrawalParams({
    int amount = 30_000,
    String accountId = 'acc1',
  }) {
    return RecordOwnerProfitWithdrawalParams(
      userId: userId,
      calendarMonthKey: monthKey,
      accountId: accountId,
      amountCop: amount,
      performedByName: 'Dueño',
      suggestedAmountCop: suggested,
      note: 'retiro mes',
    );
  }

  RecordOwnerProfitReinvestParams reinvestParams() {
    return RecordOwnerProfitReinvestParams(
      userId: userId,
      calendarMonthKey: monthKey,
      performedByName: 'Dueño',
      suggestedAmountCop: suggested,
    );
  }

  Future<({FinancialFirestoreService service, FakeFirebaseFirestore fs})>
  createContext({
    int balance = 100_000,
    bool active = true,
  }) async {
    final fake = FakeFirebaseFirestore();
    await fake.collection(names.collectionNameFinancialAccounts).doc('acc1').set({
      'user_id': userId,
      'name': 'Caja',
      'account_type': 'cash',
      'current_balance': balance,
      'is_active': active,
    });
    final fb = FirebaseService(firestore: fake);
    return (
      service: FinancialFirestoreService(firebaseService: fb),
      fs: fake,
    );
  }

  group('owner profit disposition (fake Firestore)', () {
    test('retiro: debita cuenta y crea documento determinístico', () async {
      final ctx = await createContext();
      await ctx.service.recordOwnerProfitWithdrawal(withdrawalParams());

      final acc = await ctx.fs
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc1')
          .get();
      expect((acc.data()!['current_balance'] as num).toInt(), 70_000);

      final docId = ownerProfitDispositionDocId(userId, monthKey);
      final w = await ctx.fs
          .collection(names.collectionNameOwnerProfitWithdrawals)
          .doc(docId)
          .get();
      expect(w.exists, isTrue);
      expect(w.data()!['amount_cop'], 30_000);
      expect(w.data()!['calendar_month_key'], monthKey);

      final status = await ctx.service.getOwnerProfitDispositionStatus(
        userId: userId,
        calendarMonthKey: monthKey,
      );
      expect(status, OwnerProfitDispositionStatus.withdrawn);
    });

    test('segundo retiro mismo mes rechazado', () async {
      final ctx = await createContext();
      await ctx.service.recordOwnerProfitWithdrawal(withdrawalParams());
      expect(
        () => ctx.service.recordOwnerProfitWithdrawal(
          withdrawalParams(amount: 10_000),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('reinvertir luego de retiro rechazado', () async {
      final ctx = await createContext();
      await ctx.service.recordOwnerProfitWithdrawal(withdrawalParams());
      expect(
        () => ctx.service.recordOwnerProfitReinvestDecision(reinvestParams()),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('reinvertir en mes pendiente OK y bloquea recaudar', () async {
      final ctx = await createContext();
      await ctx.service.recordOwnerProfitReinvestDecision(reinvestParams());

      final status = await ctx.service.getOwnerProfitDispositionStatus(
        userId: userId,
        calendarMonthKey: monthKey,
      );
      expect(status, OwnerProfitDispositionStatus.reinvested);

      expect(
        () => ctx.service.recordOwnerProfitWithdrawal(withdrawalParams()),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('retiro luego de reinversión rechazado', () async {
      final ctx = await createContext();
      await ctx.service.recordOwnerProfitReinvestDecision(reinvestParams());
      expect(
        () => ctx.service.recordOwnerProfitWithdrawal(withdrawalParams()),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza saldo insuficiente', () async {
      final ctx = await createContext(balance: 1000);
      expect(
        () => ctx.service.recordOwnerProfitWithdrawal(
          withdrawalParams(amount: 5000),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rechaza cuenta inactiva', () async {
      final ctx = await createContext(active: false);
      expect(
        () => ctx.service.recordOwnerProfitWithdrawal(withdrawalParams()),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
