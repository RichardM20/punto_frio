import 'package:punto_frio_donde_angel/data/models/supplier/supplier_movement_type.dart';

/// Parámetros para registrar un movimiento de saldo en un proveedor.
class RegisterSupplierMovementParams {
  /// Crea el DTO de movimiento (deuda reconocida o pago).
  RegisterSupplierMovementParams({
    required this.supplierId,
    required this.amountCop,
    required this.note,
    required this.movementType,
    this.financialAccountId = '',
    DateTime? movementDate,
    this.shiftId,
  }) : movementDate = movementDate ?? DateTime.now();

  final String supplierId;
  final int amountCop;
  final String note;
  final SupplierMovementType movementType;

  /// Cuenta debitada en pago; vacío en alta de deuda (no hay movimiento de caja).
  final String financialAccountId;
  final DateTime movementDate;

  /// Turno de caja abierto al registrar un pago a proveedor.
  final String? shiftId;
}
