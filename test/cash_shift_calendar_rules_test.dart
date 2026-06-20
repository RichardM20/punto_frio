import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_shift_calendar_rules.dart';

void main() {
  group('canOpenCashShiftAfterLastClose', () {
    test('sin cierre previo permite abrir', () {
      expect(
        canOpenCashShiftAfterLastClose(
          lastClosedAt: null,
          now: DateTime(2026, 6, 15, 10),
        ),
        isTrue,
      );
    });

    test('mismo día del último cierre bloquea apertura', () {
      final closedAt = DateTime(2026, 6, 15, 22, 30);
      final openedAt = DateTime(2026, 6, 15, 8, 0);
      final sameDayMorning = DateTime(2026, 6, 15, 23, 0);
      expect(
        canOpenCashShiftAfterLastClose(
          lastClosedAt: closedAt,
          lastClosedShiftOpenedAt: openedAt,
          now: sameDayMorning,
        ),
        isFalse,
      );
    });

    test('cierre vencido el mismo día permite abrir turno del día', () {
      final openedAt = DateTime(2026, 6, 14, 8, 0);
      final closedAt = DateTime(2026, 6, 15, 9, 0);
      final sameCloseDay = DateTime(2026, 6, 15, 10, 0);
      expect(
        canOpenCashShiftAfterLastClose(
          lastClosedAt: closedAt,
          lastClosedShiftOpenedAt: openedAt,
          now: sameCloseDay,
        ),
        isTrue,
      );
    });

    test('día siguiente al cierre permite apertura', () {
      final closedAt = DateTime(2026, 6, 15, 22, 30);
      final openedAt = DateTime(2026, 6, 15, 8, 0);
      final nextDay = DateTime(2026, 6, 16, 6, 0);
      expect(
        canOpenCashShiftAfterLastClose(
          lastClosedAt: closedAt,
          lastClosedShiftOpenedAt: openedAt,
          now: nextDay,
        ),
        isTrue,
      );
    });

    test('varios días después del cierre permite apertura', () {
      final closedAt = DateTime(2026, 6, 10, 18, 0);
      final openedAt = DateTime(2026, 6, 10, 7, 0);
      final later = DateTime(2026, 6, 15, 9, 0);
      expect(
        canOpenCashShiftAfterLastClose(
          lastClosedAt: closedAt,
          lastClosedShiftOpenedAt: openedAt,
          now: later,
        ),
        isTrue,
      );
    });
  });

  group('isOverdueCashShiftClose', () {
    test('mismo día de apertura y cierre no es vencido', () {
      expect(
        isOverdueCashShiftClose(
          openedAt: DateTime(2026, 6, 15, 8),
          closedAt: DateTime(2026, 6, 15, 22),
        ),
        isFalse,
      );
    });

    test('cierre en día posterior a apertura es vencido', () {
      expect(
        isOverdueCashShiftClose(
          openedAt: DateTime(2026, 6, 14, 8),
          closedAt: DateTime(2026, 6, 15, 9),
        ),
        isTrue,
      );
    });
  });

  group('canCloseCashShiftOnCalendarDay', () {
    test('cierre el mismo día de apertura permitido', () {
      final openedAt = DateTime(2026, 6, 15, 8, 0);
      final now = DateTime(2026, 6, 15, 21, 0);
      expect(
        canCloseCashShiftOnCalendarDay(openedAt: openedAt, now: now),
        isTrue,
      );
    });

    test('cierre en día posterior a apertura permitido (turno vencido)', () {
      final openedAt = DateTime(2026, 6, 14, 8, 0);
      final now = DateTime(2026, 6, 15, 9, 0);
      expect(
        canCloseCashShiftOnCalendarDay(openedAt: openedAt, now: now),
        isTrue,
      );
    });

    test('cierre antes del día de apertura bloqueado', () {
      final openedAt = DateTime(2026, 6, 16, 8, 0);
      final now = DateTime(2026, 6, 15, 23, 0);
      expect(
        canCloseCashShiftOnCalendarDay(openedAt: openedAt, now: now),
        isFalse,
      );
    });
  });

  group('mostRecentCashShiftClosedAt', () {
    test('retorna la fecha más reciente', () {
      final latest = mostRecentCashShiftClosedAt([
        DateTime(2026, 6, 10),
        DateTime(2026, 6, 15),
        DateTime(2026, 6, 12),
        null,
      ]);
      expect(latest, DateTime(2026, 6, 15));
    });
  });
}
