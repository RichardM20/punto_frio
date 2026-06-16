import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Parámetros para registrar un abono sobre una deuda abierta.
class RegisterDebtPaymentParams {
  /// Crea el DTO de abono.
  RegisterDebtPaymentParams({
    required this.debtId,
    required this.amountCop,
    required this.split,
    this.shiftId,
  });

  final String debtId;
  final int amountCop;
  final PaymentSplit split;

  /// Turno de caja abierto al registrar el abono.
  final String? shiftId;
}
