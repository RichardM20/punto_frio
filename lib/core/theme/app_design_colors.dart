import 'package:flutter/material.dart';

/// Colores y constantes de marca compartidas en la app.
///
/// Alineados al sistema «Blue Chip Ledger» de `docs/sem_to_sem_docs/WEB`
/// (referencia Stitch). Úsalos en [ThemeData], dashboards web y componentes
/// que necesiten el mismo lenguaje cromático en móvil y escritorio.
abstract final class AppDesignColors {
  // —— Marca primaria ——

  /// Azul marca (acciones primarias, cabeceras destacadas, tarjetas inversas).
  static const Color primary = Color(0xFF153998);

  /// Variante clara para fondos con acento primario.
  static const Color primaryLight = Color.fromARGB(255, 200, 219, 255);

  /// Variante extra-clara (badges, fondos de chip).
  static const Color primaryExtraLight = Color.fromARGB(255, 236, 242, 255);

  /// Variante oscura (íconos sobre fondos claros primarios).
  static const Color primaryDark = Color(0xFF00174C);

  /// Fondo suave de marca (p. ej. íconos circulares, hero cards).
  static const Color primarySurface = Color(0xFFDBE1FF);

  /// Texto/íconos sobre [primary].
  static const Color onPrimary = Color(0xFFFFFFFF);

  // —— Marca secundaria ——

  /// Color secundario (acciones alternativas, chips activos).
  static const Color secondary = Color(0xFF536DFE);

  static const Color onSecondary = Color(0xFFFFFFFF);

  // —— Superficies y fondo ——

  /// Texto principal sobre superficies claras.
  static const Color onSurface = Color(0xFF191C1E);
  static Color onSurface04 = Color(0xFF191C1E).withValues(alpha: 0.04);

  /// Texto secundario con más contraste que [onSurfaceVariant] (≈ grey.shade800).
  static const Color onSurfaceStrong = Color(0xFF424242);

  /// Texto/iconos secundarios sobre superficies claras (≈ grey.shade600).
  static const Color onSurfaceVariant = Color(0xFF757575);

  /// Texto terciario / apagado (≈ grey.shade700).
  static const Color onSurfaceMuted = Color(0xFF616161);

  /// Texto/iconos tenues (≈ grey.shade400).
  static const Color onSurfaceVariantLight = Color(0xFFBDBDBD);

  /// Placeholders e hints de inputs (≈ grey.shade500).
  static const Color hint = Color(0xFF9E9E9E);

  /// Lienzo con más aire (p. ej. pantallas dashboard web, scaffolds).
  static const Color background = Color(0xFFF8F9FC);

  /// Superficie de tarjeta / lienzo estándar.
  static const Color surface = Color(0xFFFFFFFF);

  static const Color outlineVariant = Color(0xFFC4C5D4);

  static const Color outline = Color(0xFF747684);

  static const Color surfaceContainerLow = Color(0xFFF2F3F6);

  // —— Neutrales / bordes ——

  /// Borde sutil tipo slate (cards, separadores de lista).
  static const Color borderSubtle = Color(0xFFF1F5F9);

  /// Borde de chip de acción (≈ Colors.black12).
  static const Color borderChip = Color(0x1F000000);

  /// Divisor estándar entre secciones.
  static const Color divider = Color(0xFFE0E0E0);

  /// Divisor estándar entre secciones.
  static const Color dividerAlpha35 = Color(0x59E0E0E0);

  // —— Semánticos ——

  /// Estados de éxito / tendencia positiva.
  static const Color success = Color(0xFF1A8754);

  /// Fondo suave de éxito (badges, indicadores).
  static const Color successSurface = Color(0xFFE8F5E9);

  /// Borde suave sobre [successSurface].
  static const Color successBorder = Color(0xFFC8E6C9);

  /// Borde más marcado en bloques de total / restante.
  static const Color successBorderStrong = Color(0xFFA5D6A7);

  /// Texto de éxito con alto contraste sobre fondos claros.
  static const Color onSuccess = Color(0xFF2E7D32);

  /// Texto de éxito muy oscuro (totales destacados).
  static const Color onSuccessStrong = Color(0xFF1B5E20);

  /// Fondo flotante del snackbar de éxito (80 % opacidad).
  static const Color successSnackbar = Color.fromRGBO(76, 175, 80, 0.8);

  /// Error / tendencia negativa / eliminación.
  static const Color error = Color(0xFFE53935);

  static const Color errorLight = Color(0xFFFFEBEE);

  /// Texto/íconos sobre [error].
  static const Color onError = Color(0xFFFFFFFF);

  /// Fondo suave de error (badges, alertas).
  static const Color errorSurface = Color(0xFFFFEBEE);

  /// Fondo flotante del snackbar de error (90 % opacidad).
  static const Color errorSnackbar = Color.fromRGBO(255, 82, 82, 0.9);

  /// Advertencia / pendiente / atención.
  static const Color warning = Color(0xFFF57C00);

  /// Texto de advertencia con alto contraste (≈ orange.shade800).
  static const Color onWarning = Color(0xFFEF6C00);

  /// Fondo suave de advertencia.
  static const Color warningSurface = Color(0xFFFFF3E0);

  /// Fondo flotante del snackbar informativo.
  static const Color infoSnackbar = Color(0xFF546E7A);

  // —— Variación de producto: frío / clima (iconos, switches, precios) ——

  /// Icono y acento del canal **frío**; mismo tono que [primary].
  static const Color variationColdIcon = primary;

  /// Fondo suave del canal frío (círculo de icono, caja de precio, resúmenes).
  static const Color variationColdSurface = Color(0xFFE8EEF9);

  /// Borde del canal frío (cajas de precio, resúmenes).
  static const Color variationColdBorder = Color(0xFFB8C9E8);

  /// Icono y acento del canal **clima** / ambiente.
  static const Color variationAmbientIcon = Color(0xFFE65100);

  /// Fondo suave del canal clima (círculo de icono, bordes claros).
  static const Color variationAmbientSurface = Color(0xFFFFF0E5);

  /// Borde del canal clima.
  static const Color variationAmbientBorder = Color(0xFFFFE0B2);
}
