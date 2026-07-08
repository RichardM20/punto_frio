import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';

/// Ejecuta trabajo pesado fuera del hilo UI cuando la plataforma lo permite.
///
/// En nativo usa [Isolate.run]; en web cede un frame antes de continuar para que
/// el diálogo de carga pueda pintarse.
Future<T> runHeavyWorkOffUi<T>(Future<T> Function() work) async {
  if (kIsWeb) {
    await Future<void>.delayed(Duration.zero);
    return work();
  }
  return Isolate.run(work);
}

/// Atajo para generación de bytes PDF.
Future<Uint8List> runPdfGenerationOffUi(
  Future<Uint8List> Function() build,
) {
  return runHeavyWorkOffUi(build);
}
