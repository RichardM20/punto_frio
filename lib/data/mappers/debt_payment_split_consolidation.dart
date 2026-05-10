import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Fusiona tramos por cuenta + método hasta como máximo **dos** filas para cumplir
/// [PaymentSplit.validateForSale] al generar el documento de venta de cierre de deuda.
///
/// Si hay más de dos combinaciones distintas, se combinan los de menor monto sucesivamente
/// hasta quedar dos (misma semántica de montos totales conservada).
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

  var out = merged.values.toList();
  if (out.length <= 2) return out;

  out.sort((a, b) => b.amountCop.compareTo(a.amountCop));
  // [PaymentSplit.validateForSale] admite como máximo 2 tramos: ir fusionando los de menor monto.
  while (out.length > 2) {
    final a = out[out.length - 2];
    final b = out[out.length - 1];
    final combined = PaymentSplit(
      financialAccountId: a.financialAccountId,
      financialAccountName: a.financialAccountName,
      amountCop: a.amountCop + b.amountCop,
      paymentMethod: a.paymentMethod,
      paymentMethodLabel: a.paymentMethodLabel,
    );
    out = [...out.take(out.length - 2), combined];
    out.sort((x, y) => y.amountCop.compareTo(x.amountCop));
  }
  return out;
}
