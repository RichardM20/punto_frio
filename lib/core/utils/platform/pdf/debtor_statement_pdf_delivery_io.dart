import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Guarda el PDF en temporal y abre la hoja de compartir (WhatsApp, etc.).
Future<void> deliverDebtorStatementPdf({
  required Uint8List bytes,
  required String fileName,
  String? shareText,
}) async {
  final dir = await getTemporaryDirectory();
  final path = '${dir.path}/$fileName';
  final file = File(path);
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(path, mimeType: 'application/pdf', name: fileName)],
      text: shareText,
      subject: shareText,
    ),
  );
}
