/// Parámetros para actualizar un deudor existente.
class UpdateDebtorParams {
  /// Crea el DTO de edición de deudor.
  const UpdateDebtorParams({
    required this.debtorId,
    required this.name,
    this.phone = '',
  });

  final String debtorId;
  final String name;
  final String phone;
}
