import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sales_cash_change.dart';

void main() {
  group('salesCashChangeHint', () {
    test('amountPaid 0 returns none', () {
      final hint = salesCashChangeHint(amountPaidCop: 0, totalDueCop: 50_000);
      expect(hint.kind, SalesCashChangeHintKind.none);
      expect(hint.amountCop, isNull);
      expect(hint.showsHint, isFalse);
    });

    test('amountPaid below total returns shortfall', () {
      final hint = salesCashChangeHint(amountPaidCop: 30_000, totalDueCop: 50_000);
      expect(hint.kind, SalesCashChangeHintKind.shortfall);
      expect(hint.amountCop, 20_000);
      expect(hint.showsHint, isTrue);
    });

    test('amountPaid equals total returns change zero', () {
      final hint = salesCashChangeHint(amountPaidCop: 50_000, totalDueCop: 50_000);
      expect(hint.kind, SalesCashChangeHintKind.change);
      expect(hint.amountCop, 0);
    });

    test('amountPaid above total returns change', () {
      final hint = salesCashChangeHint(amountPaidCop: 100_000, totalDueCop: 88_000);
      expect(hint.kind, SalesCashChangeHintKind.change);
      expect(hint.amountCop, 12_000);
    });
  });
}
