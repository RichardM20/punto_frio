/// Enumeración que representa las diferentes presentaciones de cerveza disponibles.
enum UnitType {
  unit('unit', 1, 'Unidad'),
  sixpack('sixpack', 6, 'Sixpack'),
  box('box', 24, 'Caja');

  /// Valor persistible usado en llaves de precios y documentos.
  final String value;

  /// Etiqueta legible para mostrar en interfaz.
  final String label;

  /// Cantidad de unidades físicas que representa la presentación.
  final int multiplier;

  /// Crea una presentación con su valor técnico, multiplicador y etiqueta.
  const UnitType(this.value, this.multiplier, this.label);

  /// Obtiene una presentación a partir de un valor de cadena.
  static UnitType fromString(String value) {
    return UnitType.values.firstWhere(
      (p) => p.value == value,
      orElse: () => UnitType.unit,
    );
  }

  /// Convierte la presentación a su valor de cadena.
  @override
  String toString() => value;
}
