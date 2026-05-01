/// Tipo de movimiento que afecta el saldo de un proveedor.
enum SupplierMovementType {
  newDebt('new_debt'),
  payment('payment');

  const SupplierMovementType(this.value);

  final String value;

  /// Convierte el valor persistido en Firestore al enum.
  static SupplierMovementType fromString(String? raw) {
    return SupplierMovementType.values.firstWhere(
      (item) => item.value == raw,
      orElse: () => SupplierMovementType.newDebt,
    );
  }
}
