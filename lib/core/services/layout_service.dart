/// Servicio de utilidades de layout centralizadas para la aplicación.
///
/// Aquí se colocan decisiones de visualización que dependen de las
/// dimensiones disponibles del dispositivo.
class LayoutService {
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
}
