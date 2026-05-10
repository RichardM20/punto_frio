/// Totales de cabecera al simular un abono (antes de `update` / cierre en Firestore).
///
/// Usado solo dentro de [DebtFirestoreService.registerDebtPayment].
class DebtPaymentAmounts {
  /// [total]: `total_amount_cop`; [paidBefore]: antes del abono; [newPaid]/[newRemaining]: después.
  const DebtPaymentAmounts({
    required this.total,
    required this.paidBefore,
    required this.newPaid,
    required this.newRemaining,
  });

  /// Total pactado de la deuda (COP).
  final int total;

  /// Suma abonada **antes** de este movimiento (COP).
  final int paidBefore;

  /// Suma abonada **después** de incluir el abono actual (COP).
  final int newPaid;

  /// Saldo pendiente **después** del abono; `0` implica liquidación en el flujo llamador.
  final int newRemaining;
}
