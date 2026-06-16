import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/widgets/barcode/barcode_scanner_viewfinder_overlay.dart';

/// Abre la hoja de escaneo de código de barras (solo plataformas con cámara).
void openBarcodeScannerSheet({
  required void Function(String code) onCodeDetected,
}) {
  if (kIsWeb) return;
  Get.bottomSheet<void>(
    BarcodeScannerSheet(onCodeDetected: onCodeDetected),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Vista de cámara para leer un código de barras; cierra al detectar el primero.
class BarcodeScannerSheet extends StatefulWidget {
  const BarcodeScannerSheet({super.key, required this.onCodeDetected});

  final void Function(String code) onCodeDetected;

  @override
  State<BarcodeScannerSheet> createState() => _BarcodeScannerSheetState();
}

class _BarcodeScannerSheetState extends State<BarcodeScannerSheet> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;
    final raw = barcodes.first.rawValue?.trim() ?? '';
    if (raw.isEmpty) return;
    Get.back<void>();
    widget.onCodeDetected(raw);
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;

    return RoundedDraggableSheetShell(
      maxHeight: maxH,
      title: 'Escanear código',
      backgroundColor: AppDesignColors.surface,
      titleTrailing: IconButton(
        tooltip: 'Cerrar',
        onPressed: () => Get.back<void>(),
        icon: Icon(Icons.close, color: AppDesignColors.onSurface),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              'Coloca el código de barras dentro del recuadro de la cámara.',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(controller: _controller, onDetect: _onDetect),
                    const BarcodeScannerViewfinderOverlay(),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
