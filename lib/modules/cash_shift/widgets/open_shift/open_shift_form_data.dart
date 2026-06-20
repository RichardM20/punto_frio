/// Datos recolectados en el formulario de apertura de turno.
class OpenShiftFormData {
  const OpenShiftFormData({
    required this.operatingOpenings,
    this.bankOperatingAccountId,
    this.bankOpeningBalanceCop,
  });

  final Map<String, int> operatingOpenings;
  final String? bankOperatingAccountId;
  final int? bankOpeningBalanceCop;
}
