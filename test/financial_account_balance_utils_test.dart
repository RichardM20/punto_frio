import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/financial_account_balance_utils.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';

void main() {
  FinancialAccountModel account({required int balance}) {
    return FinancialAccountModel(
      id: 'acc1',
      name: 'Nequi',
      accountType: AccountType.bank,
      currentBalance: balance,
      isActive: true,
    );
  }

  group('assertSufficientAccountBalanceForDebit', () {
    test('permite monto igual al saldo', () {
      expect(
        () => assertSufficientAccountBalanceForDebit(
          account: account(balance: 350_000),
          amountCop: 350_000,
        ),
        returnsNormally,
      );
    });

    test('rechaza monto mayor al saldo', () {
      expect(
        () => assertSufficientAccountBalanceForDebit(
          account: account(balance: 100_000),
          amountCop: 350_000,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('mensaje incluye saldo disponible y monto requerido', () {
      try {
        assertSufficientAccountBalanceForDebit(
          account: account(balance: 100_000),
          amountCop: 350_000,
        );
        fail('expected ValidationFailure');
      } on ValidationFailure catch (e) {
        expect(e.message, contains('Nequi'));
        expect(e.message, contains('100.000'));
        expect(e.message, contains('350.000'));
      }
    });
  });
}
