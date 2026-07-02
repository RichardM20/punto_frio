import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_account_routing.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

void main() {
  const routing = CashShiftRoutingContext(
    operatingCashAccountIds: {'minor1'},
    bankOperatingAccountId: 'bank1',
    mainAccountId: 'main1',
  );

  FinancialAccountModel account({
    required String id,
    AccountType type = AccountType.cash,
    bool isCajaMayor = false,
  }) {
    return FinancialAccountModel(
      id: id,
      name: id,
      accountType: type,
      currentBalance: 0,
      isActive: true,
      isCajaMayor: isCajaMayor,
    );
  }

  group('isAccountAllowedForCashShiftRouting', () {
    test('venta efectivo solo caja menor', () {
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'minor1'),
          method: AccountType.cash,
          operation: CashShiftRoutingOperation.inboundCollection,
          routing: routing,
        ),
        isTrue,
      );
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'main1', isCajaMayor: true),
          method: AccountType.cash,
          operation: CashShiftRoutingOperation.inboundCollection,
          routing: routing,
        ),
        isFalse,
      );
    });

    test('egreso efectivo solo caja mayor', () {
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'minor1'),
          method: AccountType.cash,
          operation: CashShiftRoutingOperation.outboundPayment,
          routing: routing,
        ),
        isFalse,
      );
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'main1', isCajaMayor: true),
          method: AccountType.cash,
          operation: CashShiftRoutingOperation.outboundPayment,
          routing: routing,
        ),
        isTrue,
      );
    });

    test('egreso banco permite cualquier cuenta bancaria del usuario', () {
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'bank1', type: AccountType.bank),
          method: AccountType.bank,
          operation: CashShiftRoutingOperation.outboundPayment,
          routing: routing,
        ),
        isTrue,
      );
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'bank2', type: AccountType.bank),
          method: AccountType.bank,
          operation: CashShiftRoutingOperation.outboundPayment,
          routing: routing,
        ),
        isTrue,
      );
    });

    test('banco solo cuenta del turno', () {
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'bank1', type: AccountType.bank),
          method: AccountType.bank,
          operation: CashShiftRoutingOperation.inboundCollection,
          routing: routing,
        ),
        isTrue,
      );
      expect(
        isAccountAllowedForCashShiftRouting(
          account: account(id: 'bank2', type: AccountType.bank),
          method: AccountType.bank,
          operation: CashShiftRoutingOperation.inboundCollection,
          routing: routing,
        ),
        isFalse,
      );
    });
  });

  group('validatePaymentSplitsForCashShiftRouting', () {
    test('rechaza cobro en caja mayor', () {
      final catalog = [
        account(id: 'main1', isCajaMayor: true),
        account(id: 'minor1'),
      ];
      expect(
        () => validatePaymentSplitsForCashShiftRouting(
          splits: [
            PaymentSplit.fromAccount(
              account: account(id: 'main1', isCajaMayor: true),
              amountCop: 1000,
            ),
          ],
          operation: CashShiftRoutingOperation.inboundCollection,
          catalog: catalog,
          routing: routing,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
