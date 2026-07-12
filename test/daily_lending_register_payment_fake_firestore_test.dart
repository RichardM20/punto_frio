import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_lending_params.dart';
import 'package:punto_frio_donde_angel/data/models/daily_lending/daily_loan_enums.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';
import 'package:punto_frio_donde_angel/data/services/daily_lending/daily_lending_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_daily_lending_test';
  const accountId = 'cash1';

  late FakeFirebaseFirestore fake;
  late DailyLendingFirestoreService service;

  setUp(() async {
    fake = FakeFirebaseFirestore();
    service = DailyLendingFirestoreService(
      firebaseService: FirebaseService(firestore: fake),
    );

    await fake.collection(names.collectionNameFinancialAccounts).doc(accountId).set({
      'user_id': userId,
      'name': 'Caja',
      'account_type': 'cash',
      'current_balance': 1_000_000,
      'is_active': true,
    });

    await fake.collection(names.collectionNameLoanBorrowers).doc('borrower1').set({
      'user_id': userId,
      'full_name': 'Juan Pérez',
      'address': 'Calle 1',
      'phone': '3000000000',
      'operator_user_id': userId,
      'operator_name': 'Dueño',
    });
  });

  Future<String> createLoanWithTwoInstallments() {
    return service.createLoan(
      userId: userId,
      operatorUserId: userId,
      operatorName: 'Dueño',
      params: const CreateDailyLoanParams(
        borrowerId: 'borrower1',
        principalCop: 48_000,
        interestRatePercent: 0,
        termUnit: DailyLoanTermUnit.months,
        termValue: 2,
        installmentCount: 2,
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

  test(
    'registerPayment recalculates pending installments and closes loan when saldo is paid',
    () async {
      final loanId = await createLoanWithTwoInstallments();

      await service.registerPayment(
        userId: userId,
        params: RegisterDailyLoanPaymentParams(
          loanId: loanId,
          amountCop: 15_000,
          split: paymentSplit(15_000),
        ),
      );

      final loanAfterPartial = await fake
          .collection(names.collectionNameDailyLoans)
          .doc(loanId)
          .get();
      expect(loanAfterPartial.data()!['paid_amount_cop'], 15_000);
      expect(loanAfterPartial.data()!['remaining_amount_cop'], 33_000);
      expect(loanAfterPartial.data()!['status'], 'active');

      final installmentsAfterPartial = await fake
          .collection(names.collectionNameDailyLoans)
          .doc(loanId)
          .collection(names.collectionNameDailyLoanInstallments)
          .orderBy('installment_number')
          .get();
      expect(installmentsAfterPartial.docs[0].data()['total_cop'], 31_500);
      expect(installmentsAfterPartial.docs[1].data()['total_cop'], 16_500);

      await service.registerPayment(
        userId: userId,
        params: RegisterDailyLoanPaymentParams(
          loanId: loanId,
          amountCop: 33_000,
          split: paymentSplit(33_000),
        ),
      );

      final loanAfterFull = await fake
          .collection(names.collectionNameDailyLoans)
          .doc(loanId)
          .get();
      expect(loanAfterFull.data()!['paid_amount_cop'], 48_000);
      expect(loanAfterFull.data()!['remaining_amount_cop'], 0);
      expect(loanAfterFull.data()!['status'], 'paid');

      final account = await fake
          .collection(names.collectionNameFinancialAccounts)
          .doc(accountId)
          .get();
      expect(account.data()!['current_balance'], 1_000_000 - 48_000 + 48_000);
    },
  );
}
