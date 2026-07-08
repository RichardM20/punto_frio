import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/quarter_period_range_utils.dart';

void main() {
  test('quarterRangeForPeriod Q1 2026 is ene-mar exclusive end', () {
    const period = QuarterPeriod(year: 2026, quarter: 1);
    final (start, end) = quarterRangeForPeriod(period);
    expect(start, DateTime(2026, 1, 1));
    expect(end, DateTime(2026, 4, 1));
  });

  test('quarterRangeForPeriod Q4 rolls to next year end', () {
    const period = QuarterPeriod(year: 2025, quarter: 4);
    final (start, end) = quarterRangeForPeriod(period);
    expect(start, DateTime(2025, 10, 1));
    expect(end, DateTime(2026, 1, 1));
  });

  test('availableCalendarQuarters excludes in-progress and future quarters', () {
    final inQ1 = availableCalendarQuarters(now: DateTime(2026, 2, 15));
    expect(inQ1, isEmpty);

    final afterQ1 = availableCalendarQuarters(now: DateTime(2026, 4, 1));
    expect(afterQ1.length, 1);
    expect(afterQ1.first, const QuarterPeriod(year: 2026, quarter: 1));

    final inQ3 = availableCalendarQuarters(now: DateTime(2026, 7, 7));
    expect(inQ3.length, 2);
    expect(inQ3.first, const QuarterPeriod(year: 2026, quarter: 2));
    expect(inQ3.last, const QuarterPeriod(year: 2026, quarter: 1));
  });

  test('availableCalendarQuarters does not include quarters before 2026', () {
    final quarters = availableCalendarQuarters(now: DateTime(2028, 4, 1));
    expect(quarters.any((q) => q.year < 2026), isFalse);
    expect(quarters.last, kQuarterExtractEarliestPeriod);
  });

  test('quarterFileSlug is ascii safe', () {
    const period = QuarterPeriod(year: 2026, quarter: 2);
    expect(quarterFileSlug(period), '2026_T2_abr_jun');
    expect(quarterRangeLabel(period), 'Abr - Jun 2026');
  });
}
