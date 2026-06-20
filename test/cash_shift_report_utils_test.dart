import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_report_utils.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_model.dart';
import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_status.dart';

void main() {
  group('cashShiftReportIncludesAccountInArqueo', () {
    final operatingShift = CashShiftModel(
      id: 's1',
      userId: 'u1',
      status: CashShiftStatus.closed,
      openedBy: 'op',
      openedByName: 'Op',
      openedAt: null,
      mainAccountId: 'main',
      openingBalances: const {},
      operatingOpenings: const {'minor': 10000},
      bankOperatingAccountId: 'bank1',
    );

    test('operating excluye banco del arqueo', () {
      expect(
        cashShiftReportIncludesAccountInArqueo(
          shift: operatingShift,
          accountId: 'bank1',
        ),
        isFalse,
      );
      expect(
        cashShiftReportIncludesAccountInArqueo(
          shift: operatingShift,
          accountId: 'minor',
        ),
        isTrue,
      );
      expect(
        cashShiftReportIncludesAccountInArqueo(
          shift: operatingShift,
          accountId: 'main',
        ),
        isFalse,
      );
    });
  });

  group('buildCashShiftReportBankReconciliation', () {
    test('arma bloque con datos del turno cerrado', () {
      final shift = CashShiftModel(
        id: 's1',
        userId: 'u1',
        status: CashShiftStatus.closed,
        openedBy: 'op',
        openedByName: 'Op',
        openedAt: null,
        mainAccountId: 'main',
        openingBalances: const {},
        bankOperatingAccountId: 'bank1',
        bankOpeningBalanceCop: 100000,
        bankExpectedClosingCop: 120000,
        bankClosingBalanceCop: 119000,
        bankVarianceCop: -1000,
      );

      final block = buildCashShiftReportBankReconciliation(
        shift: shift,
        accountNames: const {'bank1': 'Nequi'},
        expectedClosing: const {'bank1': 120000},
      );

      expect(block, isNotNull);
      expect(block!.accountName, 'Nequi');
      expect(block.openingBalanceCop, 100000);
      expect(block.expectedClosingCop, 120000);
      expect(block.closingBalanceCop, 119000);
      expect(block.varianceCop, -1000);
      expect(block.netMovementCop, 20000);
    });
  });
}
