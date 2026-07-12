// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_calendar_rules.dart';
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
    await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc(mainAccountId)
        .set({
          'user_id': userId,
          'name': 'Caja mayor',
          'account_type': 'cash',
          'current_balance': 100_000,
          'is_active': true,
          'is_caja_mayor': true,
        });
    return (service: service, firestore: fake);
  }

  Future<void> _seedMinorAccount(FakeFirebaseFirestore firestore) async {
    await firestore
        .collection(names.collectionNameFinancialAccounts)
        .doc('acc_minor')
        .set({
          'user_id': userId,
          'name': 'Caja POS',
          'account_type': 'cash',
          'current_balance': 0,
          'is_active': true,
          'is_caja_mayor': false,
        });
  }

  Future<void> _seedBankAccount(FakeFirebaseFirestore firestore) async {
    await firestore
        .collection(names.collectionNameFinancialAccounts)
        .doc('bank1')
        .set({
          'user_id': userId,
          'name': 'Nequi',
          'account_type': 'bank',
          'current_balance': 150_000,
          'is_active': true,
          'is_caja_mayor': false,
        });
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

    test('openShift operating transfiere fondo de mayor a menor', () async {
      final ctx = await createContext();
      await _seedMinorAccount(ctx.firestore);
      await _seedBankAccount(ctx.firestore);

      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          operatingOpenings: {'acc_minor': 30_000},
          bankOperatingAccountId: 'bank1',
          bankOpeningBalanceCop: 150_000,
        ),
      );

      final shiftDoc = await ctx.firestore
          .collection(names.collectionNameCashShifts)
          .doc(shiftId)
          .get();
      final shiftData = shiftDoc.data()!;
      expect(shiftData['operating_openings'], {'acc_minor': 30_000});
      expect(shiftData['bank_operating_account_id'], 'bank1');
      expect(shiftData['bank_opening_balance_cop'], 150_000);
      expect(shiftData['opening_balances'], {
        'acc_minor': 30_000,
        'bank1': 150_000,
      });

      final mainDoc = await ctx.firestore
          .collection(names.collectionNameFinancialAccounts)
          .doc(mainAccountId)
          .get();
      expect(mainDoc.data()!['current_balance'], 70_000);

      final minorDoc = await ctx.firestore
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc_minor')
          .get();
      expect(minorDoc.data()!['current_balance'], 30_000);

      final transfers = await ctx.firestore
          .collection(names.collectionNameBalanceTransfers)
          .get();
      expect(transfers.docs.length, 1);
      expect(transfers.docs.first.data()['shift_id'], shiftId);
    });

    test('openShift rechaza apertura el mismo día del último cierre', () async {
      final ctx = await createContext();
      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          openingBalances: {mainAccountId: 50_000},
        ),
      );

      await ctx.service.closeShift(
        CloseCashShiftParams(
          userId: userId,
          shiftId: shiftId,
          closedBy: operatorId,
          closedByName: 'Dueño',
          countedClosing: {mainAccountId: 50_000},
          expectedClosing: {mainAccountId: 50_000},
        ),
      );

      expect(
        () => ctx.service.openShift(
          OpenCashShiftParams(
            userId: userId,
            openedBy: operatorId,
            openedByName: 'Dueño',
            mainAccountId: mainAccountId,
            openingBalances: {mainAccountId: 50_000},
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('openShift permite apertura al día siguiente del cierre', () async {
      final ctx = await createContext();
      final yesterdayDay = cashShiftCalendarDay(
        DateTime.now(),
      ).subtract(const Duration(days: 1));
      final closedAt = DateTime(
        yesterdayDay.year,
        yesterdayDay.month,
        yesterdayDay.day,
        20,
        0,
      );
      await ctx.firestore
          .collection(names.collectionNameCashShifts)
          .doc('shift_closed_yesterday')
          .set({
            'user_id': userId,
            'status': CashShiftStatus.closed.value,
            'closed_at': Timestamp.fromDate(closedAt),
            'opened_at': Timestamp.fromDate(
              closedAt.subtract(const Duration(hours: 10)),
            ),
            'main_account_id': mainAccountId,
            'opening_balances': {mainAccountId: 50_000},
          });

      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          openingBalances: {mainAccountId: 40_000},
        ),
      );

      expect(shiftId, isNotEmpty);
    });

    test(
      'openShift permite apertura el día del cierre si fue turno vencido',
      () async {
        final ctx = await createContext();
        final today = cashShiftCalendarDay(DateTime.now());
        final openedDay = today.subtract(const Duration(days: 1));
        final openedAt = DateTime(
          openedDay.year,
          openedDay.month,
          openedDay.day,
          8,
          0,
        );
        final closedAt = DateTime(today.year, today.month, today.day, 9, 0);
        await ctx.firestore
            .collection(names.collectionNameCashShifts)
            .doc('shift_overdue_closed_today')
            .set({
              'user_id': userId,
              'status': CashShiftStatus.closed.value,
              'closed_at': Timestamp.fromDate(closedAt),
              'opened_at': Timestamp.fromDate(openedAt),
              'main_account_id': mainAccountId,
              'opening_balances': {mainAccountId: 50_000},
            });

        final shiftId = await ctx.service.openShift(
          OpenCashShiftParams(
            userId: userId,
            openedBy: operatorId,
            openedByName: 'Dueño',
            mainAccountId: mainAccountId,
            openingBalances: {mainAccountId: 40_000},
          ),
        );

        expect(shiftId, isNotEmpty);
      },
    );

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

    test(
      'closeShift operating no exige nota si arqueo cuadrado aunque ledger incluya caja mayor',
      () async {
        final ctx = await createContext();
        await _seedMinorAccount(ctx.firestore);

        final shiftId = await ctx.service.openShift(
          OpenCashShiftParams(
            userId: userId,
            openedBy: operatorId,
            openedByName: 'Dueño',
            mainAccountId: mainAccountId,
            operatingOpenings: {'acc_minor': 30_000},
          ),
        );

        await ctx.service.closeShift(
          CloseCashShiftParams(
            userId: userId,
            shiftId: shiftId,
            closedBy: operatorId,
            closedByName: 'Dueño',
            countedClosing: {'acc_minor': 30_000},
            expectedClosing: {
              'acc_minor': 30_000,
              mainAccountId: -30_000,
            },
          ),
        );

        final doc = await ctx.firestore
            .collection(names.collectionNameCashShifts)
            .doc(shiftId)
            .get();
        expect(doc.data()!['status'], CashShiftStatus.closed.value);
        expect(doc.data()!['notes'], isNull);
      },
    );

    test('closeShift operating consolida contado de menor a mayor', () async {
      final ctx = await createContext();
      await _seedMinorAccount(ctx.firestore);

      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          operatingOpenings: {'acc_minor': 30_000},
        ),
      );

      await ctx.service.closeShift(
        CloseCashShiftParams(
          userId: userId,
          shiftId: shiftId,
          closedBy: operatorId,
          closedByName: 'Dueño',
          countedClosing: {'acc_minor': 45_000},
          expectedClosing: {'acc_minor': 30_000},
          notes: 'Sobrante en caja POS',
        ),
      );

      final mainDoc = await ctx.firestore
          .collection(names.collectionNameFinancialAccounts)
          .doc(mainAccountId)
          .get();
      expect(mainDoc.data()!['current_balance'], 115_000);

      final minorDoc = await ctx.firestore
          .collection(names.collectionNameFinancialAccounts)
          .doc('acc_minor')
          .get();
      expect(minorDoc.data()!['current_balance'], 0);

      final transfers = await ctx.firestore
          .collection(names.collectionNameBalanceTransfers)
          .where('shift_id', isEqualTo: shiftId)
          .get();
      expect(transfers.docs.length, 2);
      final closeTransfer = transfers.docs
          .map((d) => d.data())
          .firstWhere((d) => d['note'] == 'Consolidación al cierre de turno');
      expect(closeTransfer['amount_cop'], 45_000);
      expect(closeTransfer['from_account_id'], 'acc_minor');
      expect(closeTransfer['to_account_id'], mainAccountId);
    });

    test('closeShift operating persiste conciliación bancaria', () async {
      final ctx = await createContext();
      await _seedMinorAccount(ctx.firestore);
      await _seedBankAccount(ctx.firestore);

      final shiftId = await ctx.service.openShift(
        OpenCashShiftParams(
          userId: userId,
          openedBy: operatorId,
          openedByName: 'Dueño',
          mainAccountId: mainAccountId,
          operatingOpenings: {'acc_minor': 20_000},
          bankOperatingAccountId: 'bank1',
          bankOpeningBalanceCop: 150_000,
        ),
      );

      await ctx.service.closeShift(
        CloseCashShiftParams(
          userId: userId,
          shiftId: shiftId,
          closedBy: operatorId,
          closedByName: 'Dueño',
          countedClosing: {'acc_minor': 20_000, 'bank1': 150_000},
          expectedClosing: {'acc_minor': 20_000, 'bank1': 150_000},
          bankExpectedClosingCop: 150_000,
          bankClosingBalanceCop: 148_000,
          bankVarianceCop: -2_000,
          notes: 'Comisión bancaria no registrada',
        ),
      );

      final shiftDoc = await ctx.firestore
          .collection(names.collectionNameCashShifts)
          .doc(shiftId)
          .get();
      final data = shiftDoc.data()!;
      expect(data['bank_expected_closing_cop'], 150_000);
      expect(data['bank_closing_balance_cop'], 148_000);
      expect(data['bank_variance_cop'], -2_000);
      expect(data['notes'], 'Comisión bancaria no registrada');
    });

    test(
      'closeShift acepta esperado bancario negativo con efectivo positivo',
      () async {
        final ctx = await createContext();
        await _seedMinorAccount(ctx.firestore);
        await _seedBankAccount(ctx.firestore);

        final shiftId = await ctx.service.openShift(
          OpenCashShiftParams(
            userId: userId,
            openedBy: operatorId,
            openedByName: 'Dueño',
            mainAccountId: mainAccountId,
            operatingOpenings: {'acc_minor': 20_000},
            bankOperatingAccountId: 'bank1',
            bankOpeningBalanceCop: 150_000,
          ),
        );

        // El esperado del banco quedó negativo (más egresos que saldo). El
        // esperado negativo se espeja en counted_closing, pero el efectivo
        // físico contado es positivo, así que el cierre no debe rechazarse.
        await ctx.service.closeShift(
          CloseCashShiftParams(
            userId: userId,
            shiftId: shiftId,
            closedBy: operatorId,
            closedByName: 'Dueño',
            countedClosing: {'acc_minor': 20_000, 'bank1': -30_000},
            expectedClosing: {'acc_minor': 20_000, 'bank1': -30_000},
            bankExpectedClosingCop: -30_000,
            bankClosingBalanceCop: 30_000,
            bankVarianceCop: 60_000,
            notes: 'Ajuste de conciliación bancaria',
          ),
        );

        final shiftDoc = await ctx.firestore
            .collection(names.collectionNameCashShifts)
            .doc(shiftId)
            .get();
        expect(shiftDoc.data()!['status'], CashShiftStatus.closed.value);
      },
    );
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
