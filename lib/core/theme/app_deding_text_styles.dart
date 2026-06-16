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

  static TextStyle _bodyStyle(
    FontWeight fontWeight,
    double size, [
    Color? color,
  ]) {
    return _defaultStyle(
      fontWeight,
      size,
      color ?? AppDesignColors.onSurfaceVariant,
      fontFamilyInter,
    );
  }

  static TextStyle _displayStyle(
    FontWeight fontWeight,
    double size, [
    Color? color,
  ]) {
    return _defaultStyle(
      fontWeight,
      size,
      color ?? AppDesignColors.onSurface,
      fontFamilyManrope,
    );
  }

  // —— Inter — Regular (w400) ——

  static TextStyle regularInter9([Color? color]) =>
      _bodyStyle(FontWeight.w400, 9, color);

  static TextStyle regularInter10([Color? color]) =>
      _bodyStyle(FontWeight.w400, 10, color);

  static TextStyle regularInter11([Color? color]) =>
      _bodyStyle(FontWeight.w400, 11, color);

  static TextStyle regularInter12([Color? color]) =>
      _bodyStyle(FontWeight.w400, 12, color);

  static TextStyle regularInter13([Color? color]) =>
      _bodyStyle(FontWeight.w400, 13, color);

  static TextStyle regularInter14([Color? color]) =>
      _bodyStyle(FontWeight.w400, 14, color);

  static TextStyle regularInter15([Color? color]) => regularInter14(color);

  static TextStyle regularInter16([Color? color]) =>
      _bodyStyle(FontWeight.w400, 16, color);

  // —— Inter — Semibold (w600) ——

  static TextStyle semiboldInter11([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      11,
      color ?? AppDesignColors.onSurfaceVariant,
      fontFamilyInter,
    );
  }

  static TextStyle semiboldInter12([Color? color]) {
    return _defaultStyle(FontWeight.w600, 12, color, fontFamilyInter);
  }

  static TextStyle semiboldInter13([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      13,
      color ?? AppDesignColors.onSurfaceVariant,
      fontFamilyInter,
    );
  }

  static TextStyle semiboldInter14([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      14,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle semiboldInter15([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      15,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle semiboldInter16([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      16,
      color ?? AppDesignColors.onSurfaceVariant,
      fontFamilyInter,
    );
  }

  static TextStyle semiboldInter18([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      18,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle semiboldInter20([Color? color]) {
    return _defaultStyle(
      FontWeight.w600,
      20,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  // —— Inter — Bold (w700) ——

  static TextStyle boldInter12([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      12,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle boldInter13([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      13,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle boldInter14([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      14,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    ).copyWith(height: 1.2);
  }

  static TextStyle boldInter16([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      16,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    ).copyWith(height: 1.2);
  }

  static TextStyle boldInter18([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      18,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle boldInter20([Color? color]) {
    return _defaultStyle(
      FontWeight.w700,
      20,
      color ?? AppDesignColors.onPrimary,
      fontFamilyInter,
    );
  }

  // —— Inter — ExtraBold (w800) ——

  static TextStyle extraBoldInter14([Color? color]) {
    return _defaultStyle(FontWeight.w800, 14, color, fontFamilyInter);
  }

  static TextStyle extraBoldInter16([Color? color]) {
    return _defaultStyle(
      FontWeight.w800,
      16,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle extraBoldInter18([Color? color]) {
    return _defaultStyle(
      FontWeight.w800,
      18,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  static TextStyle extraBoldInter26([Color? color]) {
    return _defaultStyle(
      FontWeight.w800,
      26,
      color ?? AppDesignColors.onSurface,
      fontFamilyInter,
    );
  }

  // —— Manrope — Display / KPI ——

  static TextStyle boldManrope18([Color? color]) =>
      _displayStyle(FontWeight.w700, 18, color);

  static TextStyle extraBoldManrope26([Color? color]) =>
      _displayStyle(FontWeight.w800, 26, color);

  static TextStyle extraBoldManrope28([Color? color]) =>
      _displayStyle(FontWeight.w800, 28, color);

  static TextStyle extraBoldManrope22([Color? color]) =>
      _displayStyle(FontWeight.w800, 22, color);

  static TextStyle extraBoldManrope32([Color? color]) =>
      _displayStyle(FontWeight.w800, 32, color);

  /// Título de AppBar sobre fondo [AppDesignColors.primary].
  static TextStyle appBarTitle([Color? color]) => boldInter20(color);
}
