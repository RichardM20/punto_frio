/// Nombre de archivo seguro para export PDF de deudor.
String debtorStatementPdfFileName({
  required String debtorName,
  required DateTime generatedAt,
}) {
  final slug = debtorName
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9áéíóúñü]+', caseSensitive: false), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  final safeSlug = slug.isEmpty ? 'deudor' : slug;
  final stamp = '${generatedAt.year}'
      '${generatedAt.month.toString().padLeft(2, '0')}'
      '${generatedAt.day.toString().padLeft(2, '0')}_'
      '${generatedAt.hour.toString().padLeft(2, '0')}'
      '${generatedAt.minute.toString().padLeft(2, '0')}';
  return 'estado_cuenta_${safeSlug}_$stamp.pdf';
}
