/// Trimestre calendario (T1 ene-mar … T4 oct-dic) para extractos y reportes.
class QuarterPeriod {
  const QuarterPeriod({required this.year, required this.quarter});

  final int year;

  /// Índice 1–4 (T1 = ene–mar).
  final int quarter;

  @override
  bool operator ==(Object other) =>
      other is QuarterPeriod && other.year == year && other.quarter == quarter;

  @override
  int get hashCode => Object.hash(year, quarter);
}

const _monthAbbrEs = [
  'Ene',
  'Feb',
  'Mar',
  'Abr',
  'May',
  'Jun',
  'Jul',
  'Ago',
  'Sep',
  'Oct',
  'Nov',
  'Dic',
];

/// Índice de trimestre calendario (1–4) para [date].
int quarterIndexForDate(DateTime date) => ((date.month - 1) ~/ 3) + 1;

/// Rango **[startInclusive, endExclusive)** alineado con consultas de ventas/compras.
(DateTime startInclusive, DateTime endExclusive) quarterRangeForPeriod(
  QuarterPeriod period,
) {
  final startMonth = (period.quarter - 1) * 3 + 1;
  final start = DateTime(period.year, startMonth, 1);
  final end = DateTime(period.year, startMonth + 3, 1);
  return (start, end);
}

/// Primer trimestre con extractos disponibles (T1 ene 2026).
const kQuarterExtractEarliestPeriod = QuarterPeriod(year: 2026, quarter: 1);

/// Trimestres calendario **cerrados** desde [kQuarterExtractEarliestPeriod] hasta
/// la fecha (más reciente primero).
///
/// Solo incluye trimestres cuyo fin calendario ya pasó (no el trimestre en curso
/// ni futuros).
List<QuarterPeriod> availableCalendarQuarters({
  DateTime? now,
}) {
  final anchor = now ?? DateTime.now();
  final items = <QuarterPeriod>[];

  for (
    var year = kQuarterExtractEarliestPeriod.year;
    year <= anchor.year;
    year++
  ) {
    final minQuarter = year == kQuarterExtractEarliestPeriod.year
        ? kQuarterExtractEarliestPeriod.quarter
        : 1;
    for (var q = minQuarter; q <= 4; q++) {
      final period = QuarterPeriod(year: year, quarter: q);
      final (_, endExclusive) = quarterRangeForPeriod(period);
      if (!anchor.isBefore(endExclusive)) {
        items.add(period);
      }
    }
  }

  return items.reversed.toList();
}

/// Etiqueta corta: `T1 2026`.
String quarterShortLabel(QuarterPeriod period) =>
    'T${period.quarter} ${period.year}';

/// Etiqueta de rango para UI/PDF: `Ene - Mar 2026` (ASCII).
String quarterRangeLabel(QuarterPeriod period) {
  final startMonth = (period.quarter - 1) * 3;
  final endMonth = startMonth + 2;
  return '${_monthAbbrEs[startMonth]} - ${_monthAbbrEs[endMonth]} ${period.year}';
}

/// Slug para nombre de archivo: `2026_T1_ene_mar`.
String quarterFileSlug(QuarterPeriod period) {
  final startMonth = (period.quarter - 1) * 3;
  final endMonth = startMonth + 2;
  return '${period.year}_T${period.quarter}_'
      '${_monthAbbrEs[startMonth].toLowerCase()}_'
      '${_monthAbbrEs[endMonth].toLowerCase()}';
}
