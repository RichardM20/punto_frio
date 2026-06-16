import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Recuadro guía sobre la vista de cámara: área clara + bordes para alinear el código.
class BarcodeScannerViewfinderOverlay extends StatelessWidget {
  const BarcodeScannerViewfinderOverlay({super.key});

  static const double _horizontalPaddingFactor = 0.1;
  static const double _scanAreaHeightFactor = 0.28;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final scanW = maxW * (1 - 2 * _horizontalPaddingFactor);
        final scanH = (scanW * _scanAreaHeightFactor).clamp(72.0, maxH * 0.35);
        final scanRect = Rect.fromCenter(
          center: Offset(maxW / 2, maxH / 2),
          width: scanW,
          height: scanH,
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _BarcodeScannerViewfinderPainter(scanRect: scanRect),
            ),
            Positioned.fromRect(
              rect: scanRect,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppDesignColors.onPrimary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: scanRect.left,
              top: scanRect.bottom + 10,
              width: scanRect.width,
              child: Text(
                'Centra el código de barras dentro del recuadro',
                textAlign: TextAlign.center,
                style: AppDesignTextStyles.semiboldInter12(
                  AppDesignColors.onPrimary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BarcodeScannerViewfinderPainter extends CustomPainter {
  _BarcodeScannerViewfinderPainter({required this.scanRect});

  final Rect scanRect;

  @override
  void paint(Canvas canvas, Size size) {
    final scrim = AppDesignColors.primaryDark.withValues(alpha: 0.58);
    final hole = RRect.fromRectAndRadius(scanRect, const Radius.circular(10));

    final overlayPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(hole)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(overlayPath, Paint()..color = scrim);

    const cornerLen = 22.0;
    const stroke = 3.0;
    final cornerPaint = Paint()
      ..color = AppDesignColors.primary
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    _drawCorner(canvas, cornerPaint, scanRect.topLeft, cornerLen, true, true);
    _drawCorner(
      canvas,
      cornerPaint,
      scanRect.topRight,
      cornerLen,
      false,
      true,
    );
    _drawCorner(
      canvas,
      cornerPaint,
      scanRect.bottomLeft,
      cornerLen,
      true,
      false,
    );
    _drawCorner(
      canvas,
      cornerPaint,
      scanRect.bottomRight,
      cornerLen,
      false,
      false,
    );
  }

  void _drawCorner(
    Canvas canvas,
    Paint paint,
    Offset origin,
    double length,
    bool left,
    bool top,
  ) {
    final dx = left ? 1.0 : -1.0;
    final dy = top ? 1.0 : -1.0;
    canvas.drawLine(origin, origin + Offset(dx * length, 0), paint);
    canvas.drawLine(origin, origin + Offset(0, dy * length), paint);
  }

  @override
  bool shouldRepaint(covariant _BarcodeScannerViewfinderPainter oldDelegate) =>
      oldDelegate.scanRect != scanRect;
}
