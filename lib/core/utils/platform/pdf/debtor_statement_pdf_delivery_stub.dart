import 'dart:typed_data';

import 'package:punto_frio_donde_angel/core/utils/platform/pdf/pdf_bytes_delivery_stub.dart';

/// Implementación por defecto (no debería invocarse en targets soportados).
Future<void> deliverDebtorStatementPdf({
  required Uint8List bytes,
  required String fileName,
  String? shareText,
}) =>
    deliverPdfBytes(bytes: bytes, fileName: fileName, shareText: shareText);
