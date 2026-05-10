/// Parámetros para registrar un proveedor.
class CreateSupplierParams {
  /// Crea el DTO de alta de proveedor.
  CreateSupplierParams({
    required this.name,
    this.phone = '',
    this.email = '',
  });

  final String name;
  final String phone;
  final String email;
}
