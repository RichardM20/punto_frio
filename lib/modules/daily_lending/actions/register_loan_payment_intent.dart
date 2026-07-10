/// Intención al abrir el registro de abono de un préstamo.
enum RegisterLoanPaymentIntent {
  /// Abono de la cuota vigente (monto editable).
  installment,

  /// Liquidación del saldo total pendiente (solo cuenta de ingreso).
  settleLoan,
}
