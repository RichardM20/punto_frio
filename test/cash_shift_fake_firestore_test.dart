import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_overdue.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_status.dart';
import 'package:punto_frio_donde_angel/data/models/financial/close_cash_shift_params.dart';
import 'package:punto_frio_donde_angel/data/models/financial/open_cash_shift_params.dart';
import 'package:punto_frio_donde_angel/data/services/financial/cash_shift_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_shift';
  const mainAccountId = 'acc_main';
  const operatorId = 'op_1';

  Future<({CashShiftFirestoreService service, FakeFirebaseFirestore firestore})>
  createContext() async {
    final fake = FakeFirebaseFirestore();
    final firebaseService = FirebaseService(firestore: fake);
    final service = CashShiftFirestoreService(firebaseService: firebaseService);
    await fake.collection(names.collectionNameFinancialAccounts).doc(mainAccountId).set({
      'user_id': userId,
      'name': 'Caja mayor',
      'account_type': 'cash',
      'current_balance': 100_000,
      'is_active': true,
      'is_caja_mayor': true,
    });
    return (service: service, firestore: fake);
  }

  group('CashShiftFirestoreService (fake Firestore)', () {
    test('openShift crea documento open con saldos de apertura', () async {
      final ctx = await createContext();
      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          openingBalances: {mainAccountId: 100_000},
        ),
      );

      final doc = await ctx.firestore
          .collection(names.collectionNameCashShifts)
          .doc(shiftId)
          .get();
      expect(doc.exists, isTrue);
      final data = doc.data()!;
      expect(data['status'], CashShiftStatus.open.value);
      expect(data['main_account_id'], mainAccountId);
      expect(data['opening_balances'], {mainAccountId: 100_000});
    });

    test('openShift rechaza segundo turno abierto', () async {
      final ctx = await createContext();
      await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          openingBalances: {mainAccountId: 50_000},
        ),
      );

      expect(
        () => ctx.service.openShift(
          OpenCashShiftParams(
            userId: userId,
            openedBy: operatorId,
            openedByName: 'Dueño',
            mainAccountId: mainAccountId,
            openingBalances: {mainAccountId: 60_000},
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('closeShift persiste arqueo y diferencias', () async {
      final ctx = await createContext();
      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          openingBalances: {mainAccountId: 100_000},
        ),
      );

      await ctx.service.closeShift(
        CloseCashShiftParams(
          userId: userId,
          shiftId: shiftId,
          closedBy: operatorId,
          closedByName: 'Dueño',
          countedClosing: {mainAccountId: 98_000},
          expectedClosing: {mainAccountId: 100_000},
          notes: 'Faltante por cambio',
        ),
      );

      final doc = await ctx.firestore
          .collection(names.collectionNameCashShifts)
          .doc(shiftId)
          .get();
      final data = doc.data()!;
      expect(data['status'], CashShiftStatus.closed.value);
      expect(data['expected_closing'], {mainAccountId: 100_000});
      expect(data['counted_closing'], {mainAccountId: 98_000});
      expect(data['variances'], {mainAccountId: -2_000});
      expect(data['notes'], 'Faltante por cambio');
    });

    test('closeShift exige nota si hay diferencia', () async {
      final ctx = await createContext();
      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          openingBalances: {mainAccountId: 10_000},
        ),
      );

      expect(
        () => ctx.service.closeShift(
          CloseCashShiftParams(
            userId: userId,
            shiftId: shiftId,
            closedBy: operatorId,
            closedByName: 'Dueño',
            countedClosing: {mainAccountId: 9_000},
            expectedClosing: {mainAccountId: 10_000},
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('isCashShiftOverdue', () {
    test('turno de ayer está vencido', () {
      final yesterday = DateTime(2026, 6, 14, 18, 0);
      final todayMorning = DateTime(2026, 6, 15, 8, 0);
      expect(
        isCashShiftOverdue(openedAt: yesterday, now: todayMorning),
        isTrue,
      );
    });

    test('turno del mismo día no está vencido', () {
      final opened = DateTime(2026, 6, 15, 7, 30);
      final now = DateTime(2026, 6, 15, 23, 0);
      expect(isCashShiftOverdue(openedAt: opened, now: now), isFalse);
    });
  });
}
