import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_operating_utils.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';

void main() {
  group('cashShiftLedgerOpeningBalances', () {
    test('usa operating_openings y banco cuando hay menores', () {
      final map = cashShiftLedgerOpeningBalances(
        openingBalances: {'legacy': 1},
        operatingOpenings: {'minor1': 50_000},
        bankOperatingAccountId: 'bank1',
        bankOpeningBalanceCop: 200_000,
      );
      expect(map, {'minor1': 50_000, 'bank1': 200_000});
    });

    test('legacy sin operating_openings', () {
      final map = cashShiftLedgerOpeningBalances(
        openingBalances: {'cash1': 10_000},
        operatingOpenings: const {},
      );
      expect(map, {'cash1': 10_000});
    });
  });

  group('minorOperatingCashAccounts', () {
    test('excluye caja mayor', () {
      final accounts = [
        FinancialAccountModel(
          id: 'main',
          name: 'Mayor',
          accountType: AccountType.cash,
          currentBalance: 100,
          isActive: true,
          isCajaMayor: true,
        ),
        FinancialAccountModel(
          id: 'pos',
          name: 'POS',
          accountType: AccountType.cash,
          currentBalance: 0,
          isActive: true,
        ),
      ];
      final minors = minorOperatingCashAccounts(accounts).toList();
      expect(minors.length, 1);
      expect(minors.first.id, 'pos');
    });
  });

  group('cashShiftArqueoAccountIds', () {
    test('operating devuelve solo menores abiertas en el turno', () {
      final ids = cashShiftArqueoAccountIdsFromMaps(
        operatingOpenings: const {'minor1': 30_000},
        openingBalances: const {'main': 100_000},
      );
      expect(ids, {'minor1'});
    });

    test('legacy devuelve cuentas de opening_balances', () {
      final ids = cashShiftArqueoAccountIdsFromMaps(
        operatingOpenings: const {},
        openingBalances: const {'main': 50_000},
      );
      expect(ids, {'main'});
    });
  });
}
