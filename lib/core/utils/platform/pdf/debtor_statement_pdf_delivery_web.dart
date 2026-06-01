import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart';

/// Descarga el PDF en el navegador.
Future<void> deliverDebtorStatementPdf({
  required Uint8List bytes,
  required String fileName,
  String? shareText,
}) async {
  final blob = Blob(
    [bytes.buffer.toJS].toJS,
    BlobPropertyBag()..type = 'application/pdf',
  );
  final url = URL.createObjectURL(blob);
  final anchor = document.createElement('a') as HTMLAnchorElement
    ..href = url
    ..download = fileName
    ..style.display = 'none';
  document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  URL.revokeObjectURL(url);
}
