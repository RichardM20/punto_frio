import 'package:flutter/foundation.dart';

import '../../services/layout_service.dart';

/// Detección de plataforma para layout escritorio vs móvil nativo.
abstract final class PlatformLayout {
  PlatformLayout._();

  /// Web o app nativa de escritorio (macOS, Windows, Linux).
  ///
  /// Usar para layout ancho, modales en lugar de bottom sheets, etc.
  /// No reemplaza [kIsWeb] en descarga PDF, escáner ni APIs exclusivas del navegador.
  static bool get isDesktopLayout {
    if (kIsWeb) return true;
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux =>
        true,
      _ => false,
    };
  }

  /// Escritorio nativo (sin navegador).
  static bool get isNativeDesktop => !kIsWeb && isDesktopLayout;

  /// Ancho mínimo de ventana en escritorio nativo (lógico, ver [LayoutService]).
  static double get nativeMinWindowWidth => LayoutService.desktopMinWindowWidth;

  /// Alto mínimo de ventana en escritorio nativo (lógico, ver [LayoutService]).
  static double get nativeMinWindowHeight => LayoutService.desktopMinWindowHeight;
}
