import 'package:flutter/material.dart';

/// Colores y constantes de marca compartidas en la app.
///
/// Alineados al sistema «Blue Chip Ledger» de `docs/sem_to_sem_docs/WEB`
/// (referencia Stitch). Úsalos en [ThemeData], dashboards web y componentes
/// que necesiten el mismo lenguaje cromático en móvil y escritorio.
abstract final class AppDesignColors {
  /// Azul marca (acciones primarias, cabeceras destacadas, tarjetas inversas).
  static const Color primary = Color(0xFF153998);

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
}
