import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Tipografías de marca registradas en `pubspec.yaml` (`assets/fonts/Inter`, `Manrope`).
///
/// Cada método usa [_defaultStyle] con la familia y el [FontWeight] indicados.
/// Tamaños disponibles: 8–42.
abstract final class AppDesignTextStyles {
  /// Cuerpo, formularios y UI general.
  static const String fontFamilyInter = 'Inter';

  /// Titulares, KPIs y énfasis display.
  static const String fontFamilyManrope = 'Manrope';

  static TextStyle _defaultStyle(
    FontWeight fontWeight,
    double size, [
    Color? color,
    String? fontFamily,
  ]) {
    return TextStyle(
      fontSize: size,
      fontWeight: fontWeight,
      color: color ?? AppDesignColors.primary,
      fontFamily: fontFamily ?? fontFamilyInter,
    );
  }

  // —— Inter ——

  /// Family: Inter
  /// Weight: Semibold (FontWeight.w600)
  /// Size: 12
  /// Color: primary (override opcional)
  static TextStyle semiboldInter12([Color? color]) {
    return _defaultStyle(FontWeight.w600, 12, color, fontFamilyInter);
  }
}
