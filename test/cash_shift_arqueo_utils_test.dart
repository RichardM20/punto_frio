import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_arqueo_utils.dart';

void main() {
  group('buildCashShiftCountedClosing', () {
    test('conserva contado de efectivo y copia esperado en bancos', () {
      final result = buildCashShiftCountedClosing(
        cashCountedByAccountId: {'cash1': 100_000, 'cash2': 50_000},
        expectedClosingByAccountId: {
          'cash1': 99_000,
          'cash2': 50_000,
          'bank1': 500_000,
        },
        cashAccountIds: {'cash1', 'cash2'},
        ledgerMirroredAccountIds: {'bank1'},
      );

      expect(result['cash1'], 100_000);
      expect(result['cash2'], 50_000);
      expect(result['bank1'], 500_000);
    });

    test('no incluye caja mayor con neto ledger negativo', () {
      final result = buildCashShiftCountedClosing(
        cashCountedByAccountId: {'minor': 140_000},
        expectedClosingByAccountId: {
          'minor': 140_000,
          'main': -195_000,
          'bank1': 791_700,
        },
        cashAccountIds: {'minor'},
        ledgerMirroredAccountIds: {'bank1'},
      );

      expect(result['minor'], 140_000);
      expect(result['bank1'], 791_700);
      expect(result.containsKey('main'), isFalse);
    });
  });
}
