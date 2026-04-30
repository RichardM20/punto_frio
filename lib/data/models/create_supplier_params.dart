/// Parámetros para registrar un proveedor.
class CreateSupplierParams {
  /// Crea el DTO de alta de proveedor.
  CreateSupplierParams({
    required this.name,
    this.phone = '',
    this.initialBalanceCop = 0,
    this.initialNote = '',
  });

  final String name;
  final String phone;
  final int initialBalanceCop;
  final String initialNote;
}
