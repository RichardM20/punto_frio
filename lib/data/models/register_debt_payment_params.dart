import 'payment_split.dart';

/// Parámetros para registrar un abono sobre una deuda abierta.
class RegisterDebtPaymentParams {
  /// Crea el DTO de abono.
  RegisterDebtPaymentParams({
    required this.debtId,
    required this.userId,
    required this.amountCop,
    required this.split,
  });

  final String debtId;
  final String userId;
  final int amountCop;
  final PaymentSplit split;
}
