import 'supplier_movement_type.dart';

/// Parámetros para registrar un movimiento de saldo en un proveedor.
class RegisterSupplierMovementParams {
  /// Crea el DTO de movimiento (deuda nueva o abono).
  RegisterSupplierMovementParams({
    required this.supplierId,
    required this.amountCop,
    required this.note,
    required this.movementType,
    this.financialAccountId = '',
    DateTime? movementDate,
  }) : movementDate = movementDate ?? DateTime.now();

  final String supplierId;
  final int amountCop;
  final String note;
  final SupplierMovementType movementType;

  /// Cuenta de la que sale el dinero del pago (obligatoria si [movementType] es pago).
  final String financialAccountId;
  final DateTime movementDate;
}
