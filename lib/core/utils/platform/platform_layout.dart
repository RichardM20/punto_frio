import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext, MediaQuery;
import 'package:get/get.dart';

import '../../services/layout_service.dart';

/// Detección de plataforma para layout escritorio vs móvil nativo.
abstract final class PlatformLayout {
  PlatformLayout._();

  /// Web o app nativa de escritorio (macOS, Windows, Linux).
  ///
  /// Usar para layout ancho, modales en lugar de bottom sheets, etc.
  /// No reemplaza [kIsWeb] en descarga PDF, escáner ni APIs exclusivas del navegador.
  ///
  /// En navegador móvil preferir [usesWideLayout] / [usesWideLayoutForCurrentView]:
  /// aquí `kIsWeb` devuelve `true` aunque el viewport sea estrecho.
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

  /// Layout ancho (body web, modales): [isDesktopLayout] **y** ancho útil mayor al
  /// tope de columna de formulario ([LayoutService.formColumnMaxWidth]).
  ///
  /// En teléfono con navegador devuelve `false` → sheets y vistas mobile.
  static bool usesWideLayout(double viewportWidth) {
    return isDesktopLayout && viewportWidth > LayoutService.formColumnMaxWidth;
  }

  /// Igual que [usesWideLayout] con el ancho del [context] actual.
  static bool usesWideLayoutForContext(BuildContext context) {
    return usesWideLayout(MediaQuery.sizeOf(context).width);
  }

  /// Igual que [usesWideLayout] con el viewport de la ruta GetX activa.
  ///
  /// Si no hay [context] ni árbol montado, devuelve `false` (vista mobile).
  static bool get usesWideLayoutForCurrentView {
    final ctx = Get.key.currentContext ?? Get.context;
    if (ctx == null) return false;
    return usesWideLayoutForContext(ctx);
  }

  /// Escritorio nativo (sin navegador).
  static bool get isNativeDesktop => !kIsWeb && isDesktopLayout;

  /// Ancho mínimo de ventana en escritorio nativo (lógico, ver [LayoutService]).
  static double get nativeMinWindowWidth => LayoutService.desktopMinWindowWidth;

  /// Alto mínimo de ventana en escritorio nativo (lógico, ver [LayoutService]).
  static double get nativeMinWindowHeight => LayoutService.desktopMinWindowHeight;
}
