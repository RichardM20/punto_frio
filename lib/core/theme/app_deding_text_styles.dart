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

  /// Family: Inter
  /// Weight: Bold (FontWeight.w700)
  /// Size: 14 · height: 1.2
  /// Color: onSurface (override opcional)
  static TextStyle boldInter14([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      14,
      color ?? AppDesignColors.onSurface,
    ).copyWith(height: 1.2);
  }

  /// Family: Inter
  /// Weight: Bold (FontWeight.w700)
  /// Size: 16 · height: 1.2
  /// Color: onSurface (override opcional)
  static TextStyle boldInter16([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      16,
      color ?? AppDesignColors.onSurface,
    ).copyWith(height: 1.2);
  }

  /// Family: Inter
  /// Weight: Regular (FontWeight.w400)
  /// Size: 12
  /// Color: onSurfaceVariant (override opcional)
  static TextStyle regularInter12([Color? color]) {
    return _defaultStyle(
      FontWeight.w400,
      12,
      color ?? AppDesignColors.onSurfaceVariant,
    );
  }

  /// Family: Inter
  /// Weight: ExtraBold (FontWeight.w800)
  /// Size: 14
  /// Color: primary (override opcional)
  static TextStyle extraBoldInter14([Color? color]) {
    return _defaultStyle(FontWeight.w800, 14, color);
  }

  /// Family: Inter
  /// Weight: Semibold (FontWeight.w600)
  /// Size: 20
  /// Color: onSurface (override opcional)
  static TextStyle semiboldInter20([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      20,
      color ?? AppDesignColors.onSurface,
    );
  }

  /// Family: Inter
  /// Weight: Semibold (FontWeight.w600)
  /// Size: 16
  /// Color: onSurfaceVariant (override opcional)
  static TextStyle semiboldInter16([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      16,
      color ?? AppDesignColors.onSurfaceVariant,
    );
  }

  /// Family: Inter
  /// Weight: Regular (FontWeight.w400)
  /// Size: 14
  /// Color: onSurfaceVariant (override opcional)
  static TextStyle regularInter15([Color? color]) {
    return _defaultStyle(
      FontWeight.w400,
      14,
      color ?? AppDesignColors.onSurfaceVariant,
    );
  }
}
