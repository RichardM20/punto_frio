import 'package:flutter/material.dart';

/// Colores y constantes de marca compartidas en la app.
///
/// Alineados al sistema «Blue Chip Ledger» de `docs/sem_to_sem_docs/WEB`
/// (referencia Stitch). Úsalos en [ThemeData], dashboards web y componentes
/// que necesiten el mismo lenguaje cromático en móvil y escritorio.
/// Alias de compatibilidad — todo el código existente usa [AppDesignTokens].
typedef AppDesignTokens = AppDesignColors;

abstract final class AppDesignColors {
  /// Azul marca (acciones primarias, cabeceras destacadas, tarjetas inversas).
  static const Color primary = Color(0xFF153998);

  static const Color primaryLight = Color.fromARGB(255, 200, 219, 255);
  static const Color primaryExtraLight = Color.fromARGB(255, 236, 242, 255);

  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Texto principal sobre superficies claras.
  static const Color onSurface = Color(0xFF191C1E);

  /// Lienzo con más aire (p. ej. pantallas dashboard web).
  static const Color background = Color(0xFFF8F9FC);

  /// Superficie de tarjeta / lienzo estándar.
  static const Color surface = Color(0xFFFFFFFF);

  static const Color outlineVariant = Color(0xFFC4C5D4);

  static const Color outline = Color(0xFF747684);

  static const Color surfaceContainerLow = Color(0xFFF2F3F6);

  /// Estados de éxito / tendencia positiva.
  static const Color success = Color(0xFF1A8754);

  // —— Variación de producto: frío / clima (iconos, switches, precios) ——

  /// Icono y acento del canal **frío**; mismo tono que [primary].
  static const Color variationColdIcon = primary;

  /// Fondo suave del canal frío (círculo de icono, caja de precio, resúmenes).
  static const Color variationColdSurface = Color(0xFFE8EEF9);

  /// Icono y acento del canal **clima** / ambiente.
  static const Color variationAmbientIcon = Color(0xFFE65100);

  /// Fondo suave del canal clima (círculo de icono, bordes claros).
  static const Color variationAmbientSurface = Color(0xFFFFF0E5);
}
