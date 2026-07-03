import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/mappers/debt_payment_split_consolidation.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

PaymentSplit _split({
  required String accountId,
  required String name,
  required int amount,
  AccountType method = AccountType.cash,
}) {
  return PaymentSplit(
    financialAccountId: accountId,
    financialAccountName: name,
    amountCop: amount,
    paymentMethod: method.value,
    paymentMethodLabel: method.displayName,
  );
}

void main() {
  group('consolidateSplitsForSaleLedger', () {
    test('fusiona varios abonos en efectivo de distintas cuentas en un tramo', () {
      final result = consolidateSplitsForSaleLedger([
        _split(accountId: 'minor1', name: 'Caja POS', amount: 200_000),
        _split(accountId: 'minor2', name: 'Caja menor', amount: 329_300),
        _split(accountId: 'minor2', name: 'Caja menor', amount: 38_750),
      ]);

      expect(result.length, 1);
      expect(result.first.paymentMethod, AccountType.cash.value);
      expect(result.first.amountCop, 568_050);
      expect(() => PaymentSplit.validateForSale(splits: result), returnsNormally);
      expect(() => validateConsolidatedLedgerSaleSplits(result), returnsNormally);
    });

    test('conserva efectivo y banco como dos tramos válidos', () {
      final result = consolidateSplitsForSaleLedger([
        _split(accountId: 'minor1', name: 'Caja POS', amount: 300_000),
        _split(
          accountId: 'bank1',
          name: 'Nequi',
          amount: 268_050,
          method: AccountType.bank,
        ),
      ]);

      expect(result.length, 2);
      expect(
        result.map((s) => s.paymentMethod).toSet(),
        {AccountType.cash.value, AccountType.bank.value},
      );
      expect(() => PaymentSplit.validateForSale(splits: result), returnsNormally);
      expect(() => validateConsolidatedLedgerSaleSplits(result), returnsNormally);
    });
  });
}
