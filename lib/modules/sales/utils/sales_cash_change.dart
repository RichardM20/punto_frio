/// Resultado informativo del cálculo de vuelto o faltante en registro de venta.
enum SalesCashChangeHintKind { none, shortfall, change }

/// Monto de vuelto o faltante según [kind]; `null` si [kind] es [SalesCashChangeHintKind.none].
class SalesCashChangeHint {
  const SalesCashChangeHint._(this.kind, this.amountCop);

  final SalesCashChangeHintKind kind;
  final int? amountCop;

  static const SalesCashChangeHint none = SalesCashChangeHint._(
    SalesCashChangeHintKind.none,
    null,
  );

  bool get showsHint => kind != SalesCashChangeHintKind.none;
}

/// Calcula vuelto o faltante: solo informativo, no valida cobro.
///
/// [amountPaidCop] 0 = sin entrada; si &gt; 0 y &lt; [totalDueCop] → faltante;
/// si &gt;= [totalDueCop] → vuelto (puede ser 0).
SalesCashChangeHint salesCashChangeHint({
  required int amountPaidCop,
  required int totalDueCop,
}) {
  if (amountPaidCop <= 0) return SalesCashChangeHint.none;
  if (amountPaidCop < totalDueCop) {
    return SalesCashChangeHint._(
      SalesCashChangeHintKind.shortfall,
      totalDueCop - amountPaidCop,
    );
  }
  return SalesCashChangeHint._(
    SalesCashChangeHintKind.change,
    amountPaidCop - totalDueCop,
  );
}
