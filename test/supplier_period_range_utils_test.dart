import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/periods/supplier_period_range_utils.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_period_filter.dart';

void main() {
  final anchor = DateTime(2026, 5, 7); // miércoles

  test('día: rango de 24h en la fecha ancla', () {
    final r = supplierRangeForFilter(PeriodFilter.day, anchor: anchor);
    expect(r.$1, DateTime(2026, 5, 7));
    expect(r.$2, DateTime(2026, 5, 8));
  });

  test('semana: lunes a domingo de la semana que contiene el ancla', () {
    final r = supplierRangeForFilter(PeriodFilter.week, anchor: anchor);
    expect(r.$1, DateTime(2026, 5, 4)); // lun 4 may
    expect(r.$2, DateTime(2026, 5, 11));
  });

  test('mes: primer día a primer día del mes siguiente', () {
    final r = supplierRangeForFilter(PeriodFilter.month, anchor: anchor);
    expect(r.$1, DateTime(2026, 5, 1));
    expect(r.$2, DateTime(2026, 6, 1));
  });

  test('mes diciembre cruza de año', () {
    final r = supplierRangeForFilter(
      PeriodFilter.month,
      anchor: DateTime(2026, 12, 15),
    );
    expect(r.$1, DateTime(2026, 12, 1));
    expect(r.$2, DateTime(2027, 1, 1));
  });
}
