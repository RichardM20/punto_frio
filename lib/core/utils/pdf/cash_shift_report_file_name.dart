/// Nombre de archivo seguro para export PDF del Reporte Z.
String cashShiftReportPdfFileName({
  required DateTime generatedAt,
  String? shiftId,
}) {
  final stamp = '${generatedAt.year}'
      '${generatedAt.month.toString().padLeft(2, '0')}'
      '${generatedAt.day.toString().padLeft(2, '0')}_'
      '${generatedAt.hour.toString().padLeft(2, '0')}'
      '${generatedAt.minute.toString().padLeft(2, '0')}';
  final suffix = shiftId != null && shiftId.isNotEmpty
      ? '_${shiftId.substring(0, shiftId.length.clamp(0, 8))}'
      : '';
  return 'reporte_z$stamp$suffix.pdf';
}
