/// Enumeración de temperatura comercial para venta de producto.
///
/// El `value` debe coincidir con las llaves del mapa de precios almacenado
/// en Firestore para resolver correctamente el precio por configuración.
enum Temperature {
  cold('fria', 'Fría ❄️'),
  ambient('Caliente', 'Caliente ☀️');

  // El valor que coincide con las llaves de tu mapa de precios en Firestore (fria/clima)
  final String value;
  // El texto que verá el usuario en la interfaz
  final String label;

  const Temperature(this.value, this.label);

  /// Obtiene la temperatura desde un string (útil si viene de la base de datos)
  static Temperature fromString(String value) {
    return Temperature.values.firstWhere(
      (t) => t.value == value,
      orElse: () => Temperature.cold,
    );
  }

  /// Retorna el valor persistible en base de datos.
  @override
  String toString() => value;
}
