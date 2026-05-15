/// Estado de disposición mensual del dueño para un `calendar_month_key`.
enum OwnerProfitDispositionStatus {
  /// Aún no hay retiro ni decisión de reinversión.
  pending,

  /// Existe documento en `owner_profit_withdrawals`.
  withdrawn,

  /// Existe documento en `owner_profit_reinvest_decisions`.
  reinvested,
}
