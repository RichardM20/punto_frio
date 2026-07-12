import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_lending_params.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';
import 'package:punto_frio_donde_angel/data/services/daily_lending/daily_lending_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

/// Pruebas de estrés para cobra diarios: verifican que crear préstamos con
/// muchas cuotas y registrar abonos libres en volumen no degrade la
/// consistencia ni se cuelgue, y que el tope de cuotas proteja el límite de
/// 500 operaciones por transacción de Firestore.
void main() {
  const userId = 'user_daily_lending_stress';
  const accountId = 'cash1';
  const initialBalance = 100_000_000;

  late FakeFirebaseFirestore fake;
  late DailyLendingFirestoreService service;

  setUp(() async {
    fake = FakeFirebaseFirestore();
    service = DailyLendingFirestoreService(
      firebaseService: FirebaseService(firestore: fake),
    );

    await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc(accountId)
        .set({
          'user_id': userId,
          'name': 'Caja',
          'account_type': 'cash',
          'current_balance': initialBalance,
          'is_active': true,
        });

    await fake
        .collection(names.collectionNameLoanBorrowers)
        .doc('borrower1')
        .set({
          'user_id': userId,
          'full_name': 'Juan Pérez',
          'address': 'Calle 1',
          'phone': '3000000000',
          'operator_user_id': userId,
          'operator_name': 'Dueño',
        });
  });

  Future<String> createDailyLoan({
    required int totalDueCop,
    required int installmentCount,
  }) {
    return service.createLoan(
      userId: userId,
      operatorUserId: userId,
      operatorName: 'Dueño',
      params: CreateDailyLoanParams(
        borrowerId: 'borrower1',
        principalCop: totalDueCop,
        interestRatePercent: 0,
        termUnit: DailyLoanTermUnit.days,
        termValue: installmentCount,
        installmentCount: installmentCount,
        disbursementAccountId: accountId,
        amountInputMode: DailyLoanAmountInputMode.totalDue,
      ),
    );
  }

  PaymentSplit paymentSplit(int amountCop) {
    return PaymentSplit(
      financialAccountId: accountId,
      financialAccountName: 'Caja',
      amountCop: amountCop,
      paymentMethod: 'cash',
      paymentMethodLabel: 'Efectivo',
    );
  }

  Future<Map<String, dynamic>> loanData(String loanId) async {
    final snap =
        await fake.collection(names.collectionNameDailyLoans).doc(loanId).get();
    return snap.data()!;
  }

  Future<List<Map<String, dynamic>>> installments(String loanId) async {
    final snap = await fake
        .collection(names.collectionNameDailyLoans)
        .doc(loanId)
        .collection(names.collectionNameDailyLoanInstallments)
        .orderBy('installment_number')
        .get();
    return snap.docs.map((d) => d.data()).toList();
  }

  test('createLoan persists a full year of daily installments', () async {
    const count = DailyLendingFirestoreService.maxInstallmentCount;
    final sw = Stopwatch()..start();
    final loanId = await createDailyLoan(
      totalDueCop: 3_660_000,
      installmentCount: count,
    );
    sw.stop();

    final rows = await installments(loanId);
    expect(rows.length, count);

    final totalPlanned = rows.fold<int>(
      0,
      (sum, r) => sum + (r['total_cop'] as num).toInt(),
    );
    expect(totalPlanned, 3_660_000);

    // Sanidad de rendimiento: no debe tardar de forma patológica.
    expect(sw.elapsedMilliseconds, lessThan(20_000));
  });

  test('createLoan rejects installment counts above the safe limit', () async {
    expect(
      () => createDailyLoan(
        totalDueCop: 5_000_000,
        installmentCount:
            DailyLendingFirestoreService.maxInstallmentCount + 1,
      ),
      throwsA(isA<Exception>()),
    );

    // No debe quedar rastro del préstamo ni descontar el saldo.
    final loans = await fake
        .collection(names.collectionNameDailyLoans)
        .where('user_id', isEqualTo: userId)
        .get();
    expect(loans.docs, isEmpty);

    final account = await fake
        .collection(names.collectionNameFinancialAccounts)
        .doc(accountId)
        .get();
    expect(account.data()!['current_balance'], initialBalance);
  });

  test(
    'many sequential free payments recalculate installments without drift and close the loan',
    () async {
      const count = 120;
      const totalDue = 1_200_000;
      final loanId = await createDailyLoan(
        totalDueCop: totalDue,
        installmentCount: count,
      );

      const paymentCount = 60;
      const perPayment = totalDue ~/ paymentCount; // 20_000

      final sw = Stopwatch()..start();
      var expectedPaid = 0;
      for (var i = 0; i < paymentCount; i++) {
        await service.registerPayment(
          userId: userId,
          params: RegisterDailyLoanPaymentParams(
            loanId: loanId,
            amountCop: perPayment,
            split: paymentSplit(perPayment),
          ),
        );
        expectedPaid += perPayment;

        final data = await loanData(loanId);
        expect(data['paid_amount_cop'], expectedPaid);
        expect(data['remaining_amount_cop'], totalDue - expectedPaid);

        // Invariante clave: las cuotas siempre suman el total pactado.
        final rows = await installments(loanId);
        final plannedTotal = rows.fold<int>(
          0,
          (sum, r) => sum + (r['total_cop'] as num).toInt(),
        );
        expect(plannedTotal, totalDue, reason: 'drift en abono #$i');
      }
      sw.stop();

      final finalData = await loanData(loanId);
      expect(finalData['status'], 'paid');
      expect(finalData['remaining_amount_cop'], 0);
      expect(finalData['paid_amount_cop'], totalDue);

      final account = await fake
          .collection(names.collectionNameFinancialAccounts)
          .doc(accountId)
          .get();
      expect(account.data()!['current_balance'], initialBalance);

      // Sanidad de rendimiento sobre 60 transacciones consecutivas.
      expect(sw.elapsedMilliseconds, lessThan(30_000));
    },
  );

  test('single large free payment settles a high-installment loan at once', () async {
    const count = 200;
    const totalDue = 2_000_000;
    final loanId = await createDailyLoan(
      totalDueCop: totalDue,
      installmentCount: count,
    );

    await service.registerPayment(
      userId: userId,
      params: RegisterDailyLoanPaymentParams(
        loanId: loanId,
        amountCop: totalDue,
        split: paymentSplit(totalDue),
      ),
    );

    final data = await loanData(loanId);
    expect(data['status'], 'paid');
    expect(data['remaining_amount_cop'], 0);
  });
}
