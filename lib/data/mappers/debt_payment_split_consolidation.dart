import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Fusiona tramos por cuenta + método y luego por **tipo de método** (efectivo / banco)
/// para cumplir [PaymentSplit.validateForSale] al generar la venta ledger de cierre de deuda.
///
/// Un fiado puede tener muchos abonos parciales en la misma forma de pago (incluso en
/// cuentas distintas); la venta de cierre es solo registro contable (sin nueva acreditación),
/// por lo que basta con como máximo un tramo por método.
List<PaymentSplit> consolidateSplitsForSaleLedger(List<PaymentSplit> parts) {
  if (parts.isEmpty) return const [];

  final merged = <String, PaymentSplit>{};
  for (final p in parts) {
    final key = '${p.financialAccountId.trim()}|${p.paymentMethod}';
    merged.update(
      key,
      (prev) => PaymentSplit(
        financialAccountId: prev.financialAccountId,
        financialAccountName: prev.financialAccountName,
        amountCop: prev.amountCop + p.amountCop,
        paymentMethod: prev.paymentMethod,
        paymentMethodLabel: prev.paymentMethodLabel,
      ),
      ifAbsent: () => p,
    );
  }

  return _consolidateByPaymentMethod(merged.values.toList());
}

List<PaymentSplit> _consolidateByPaymentMethod(List<PaymentSplit> splits) {
  if (splits.length <= 1) return splits;

  final byMethod = <String, List<PaymentSplit>>{};
  for (final split in splits) {
    byMethod.putIfAbsent(split.paymentMethod, () => []).add(split);
  }

  final out = <PaymentSplit>[];
  for (final group in byMethod.values) {
    if (group.length == 1) {
      out.add(group.first);
      continue;
    }
    group.sort((a, b) => b.amountCop.compareTo(a.amountCop));
    final primary = group.first;
    final total = group.fold<int>(0, (sum, s) => sum + s.amountCop);
    out.add(
      PaymentSplit(
        financialAccountId: primary.financialAccountId,
        financialAccountName: primary.financialAccountName,
        amountCop: total,
        paymentMethod: primary.paymentMethod,
        paymentMethodLabel: primary.paymentMethodLabel,
      ),
    );
  }

  out.sort((a, b) {
    final typeA = AccountType.fromValue(a.paymentMethod);
    final typeB = AccountType.fromValue(b.paymentMethod);
    if (typeA != typeB) {
      return typeA == AccountType.cash ? -1 : 1;
    }
    return b.amountCop.compareTo(a.amountCop);
  });
  return out;
}

/// Valida tramos ya consolidados para la venta ledger de cierre de fiado.
void validateConsolidatedLedgerSaleSplits(List<PaymentSplit> splits) {
  PaymentSplit.validateForSale(splits: splits);
}
