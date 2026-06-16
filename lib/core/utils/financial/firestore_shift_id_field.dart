/// Campos opcionales de turno de caja en documentos Firestore operativos.
Map<String, dynamic> firestoreShiftIdFields(String? shiftId) {
  final trimmed = shiftId?.trim() ?? '';
  if (trimmed.isEmpty) return const {};
  return {'shift_id': trimmed};
}
