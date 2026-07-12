import 'dart:math' as math;

import 'package:flutter/widgets.dart' show BuildContext, MediaQuery;

/// Métricas derivadas del ancho disponible para el panel de cuentas financieras.
///
/// Calculadas por [LayoutService.financialAccountsLayoutForWidth].
class FinancialAccountsLayoutMetrics {
  const FinancialAccountsLayoutMetrics({
    required this.rawWidth,
    required this.contentWidth,
    required this.useWrap,
    required this.horizontalPadding,
  });

  /// Ancho máximo reportado por el [LayoutBuilder] (viewport del panel).
  final double rawWidth;

  /// Ancho efectivo del contenido, acotado por [LayoutService.maxContentWidth].
  final double contentWidth;

  /// Si es verdadero, las cuentas se muestran en [Wrap]; si no, en scroll horizontal.
  final bool useWrap;

  /// Padding horizontal simétrico del panel según el ancho disponible.
  final double horizontalPadding;
}

/// Servicio de utilidades de layout centralizadas para la aplicación.
///
/// Aquí se colocan decisiones de visualización que dependen de las
/// dimensiones disponibles del dispositivo.
class LayoutService {
  /// Ancho máximo del contenido principal en web / pantallas grandes.
  static const double maxContentWidth = 1200;

  /// Ancho máximo de una columna de formulario (compra, ingreso de saldo, etc.) en vista ancha.
  ///
  /// Evita campos y desplegables demasiado anchos en escritorio; en móvil se usa todo el ancho útil.
  static const double formColumnMaxWidth = 700;

  /// Columna de login / registro (más estrecha que formularios de negocio).
  static const double authFormMaxWidth = 450;

  /// Listados de historial tipo tarjeta (transferencias, ingresos de saldo).
  static const double historyListMaxWidth = 720;

  /// Tabla de conteo de arqueo en escritorio (producto + stock + unidades).
  static const double inventoryPeriodCountTableMaxWidth = 820;

  /// A partir de este ancho se considera vista “ancha” (tablet / escritorio): p. ej. centrar formularios.
  static const double wideLayoutBreakpoint = 640;

  /// Ancho mínimo de ventana en macOS / Windows / Linux (impide tamaño móvil).
  static const double desktopMinWindowWidth = 920;

  /// Alto mínimo de ventana en macOS / Windows / Linux.
  static const double desktopMinWindowHeight = 640;

  /// Tamaño inicial recomendado al abrir la app en escritorio nativo.
  static const double desktopDefaultWindowWidth = 1280;

  static const double desktopDefaultWindowHeight = 720;

  /// Márgenes horizontales de «Semana a semana» en web (contenido casi a ancho completo).
  static double weekSummaryWebHorizontalPadding(double viewportWidth) {
    if (viewportWidth >= 1400) return 48;
    if (viewportWidth >= 1000) return 40;
    if (viewportWidth >= 800) return 32;
    return 24;
  }

  /// Ancho interior útil en web (viewport menos márgenes); sin tope central tipo 1024 px.
  ///
  /// Útil si en el futuro se vuelve a centrar un bloque con [ConstrainedBox].
  static double weekSummaryWebContentWidth(double viewportWidth) {
    final pad = weekSummaryWebHorizontalPadding(viewportWidth);
    return math.max(0.0, viewportWidth - 2 * pad);
  }

  /// Ancho máximo de cada tarjeta de inventario en móvil (lista de una columna centrada).
  static const double inventoryMobileCardMaxWidth = 380;

  /// Por debajo de este ancho del viewport de inventario se usa lista en lugar de grid.
  static const double inventoryUseGridMinWidth = wideLayoutBreakpoint;

  /// A partir de este ancho, el panel de cuentas financieras usa [Wrap] en lugar de scroll horizontal.
  static const double financialAccountsWrapBreakpoint = wideLayoutBreakpoint;

  /// A partir de este ancho, el panel de cuentas usa padding horizontal amplio (24 px).
  static const double financialAccountsWidePaddingBreakpoint = 800;

  /// Calcula [FinancialAccountsLayoutMetrics] a partir del ancho máximo del [LayoutBuilder].
  static FinancialAccountsLayoutMetrics financialAccountsLayoutForWidth(
    double maxWidth, {
    double? widePadding,
  }) {
    return FinancialAccountsLayoutMetrics(
      rawWidth: maxWidth,
      contentWidth: math.min(maxWidth, maxContentWidth),
      useWrap: maxWidth >= financialAccountsWrapBreakpoint,
      horizontalPadding:
          widePadding ??
          (maxWidth >= financialAccountsWidePaddingBreakpoint ? 24.0 : 16.0),
    );
  }

  /// Determina cuántas columnas debe tener un grid según el ancho disponible.
  ///
  /// Este método encapsula la lógica de adaptabilidad de UI y permite que los
  /// widgets permanezcan limpios y sin cálculos directos de diseño.
  static int crossAxisCountForWidth(double width) {
    if (width < 300) return 1;
    if (width < 500) return 2;
    if (width < 700) return 3;
    if (width < 1000) return 4;
    if (width < 1200) return 5;
    return 7;
  }

  /// Ancho lógico de la pantalla según [MediaQuery] (no incluye insets del sistema salvo lo que expone el query).
  static double screenW(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  /// Ancho máximo recomendado para el cuerpo de un diálogo.
  ///
  /// No supera 440 px y deja al menos 48 px de margen respecto al ancho total,
  /// para que el diálogo no llegue a los bordes en pantallas estrechas.
  static double dialogMaxW(BuildContext context) =>
      math.min(440.0, screenW(context) - 48);

  /// Ancho máximo de bottom sheets en vista ancha (escritorio / tablet).
  static double bottomSheetMaxW(BuildContext context) =>
      math.min(520.0, screenW(context) - 48);

  /// Mitad del espacio horizontal sobrante cuando el diálogo ocupa [dialogMaxW].
  ///
  /// Sirve como inset horizontal simétrico (por lado) para centrar el diálogo;
  /// el valor mínimo es 16 para evitar márgenes nulos o negativos en layouts raros.
  static double dialogMaxWidth(BuildContext context) {
    return math.max(16.0, (screenW(context) - dialogMaxW(context)) / 2);
  }
}
