import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_expected_closing.dart';

void main() {
  group('cashShiftArqueoVariancesRequireNotes', () {
    test('no exige nota si la diferencia neta del arqueo es cero', () {
      expect(
        cashShiftArqueoVariancesRequireNotes(
          variances: const {'minor1': 1_000, 'minor2': -1_000, 'main': 50_000},
          arqueoAccountIds: {'minor1', 'minor2'},
        ),
        isFalse,
      );
    });

    test('no exige nota por cuentas fuera del arqueo (p. ej. caja mayor)', () {
      expect(
        cashShiftArqueoVariancesRequireNotes(
          variances: const {'minor': 0, 'main': 195_000},
          arqueoAccountIds: {'minor'},
        ),
        isFalse,
      );
    });

    test('exige nota si el arqueo tiene diferencia neta', () {
      expect(
        cashShiftArqueoVariancesRequireNotes(
          variances: const {'minor': -2_000},
          arqueoAccountIds: {'minor'},
        ),
        isTrue,
      );
    });

    test('exige nota por conciliación bancaria con diferencia', () {
      expect(
        cashShiftCloseRequiresNotes(
          variances: const {'minor': 0, 'bank1': 0},
          arqueoAccountIds: {'minor'},
          bankVarianceCop: -2_000,
        ),
        isTrue,
      );
      expect(
        cashShiftCloseRequiresNotes(
          variances: const {'minor': 0, 'bank1': 0},
          arqueoAccountIds: {'minor'},
          bankVarianceCop: 0,
        ),
        isFalse,
      );
    });
  });

  group('filterVariancesForArqueoPersist', () {
    test('solo persiste cuentas del arqueo', () {
      final filtered = filterVariancesForArqueoPersist(
        variances: const {'minor': 0, 'main': 195_000, 'bank1': 0},
        arqueoAccountIds: {'minor'},
      );
      expect(filtered, {'minor': 0});
      expect(filtered.containsKey('main'), isFalse);
    });
  });
}
