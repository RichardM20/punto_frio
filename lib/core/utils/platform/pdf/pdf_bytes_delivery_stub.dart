import 'dart:typed_data';

/// Implementación por defecto (no debería invocarse en targets soportados).
Future<void> deliverPdfBytes({
  required Uint8List bytes,
  required String fileName,
  String? shareText,
}) {
  throw UnsupportedError(
    'Export PDF no disponible en esta plataforma.',
  );
}
