/// Enum que representa los tipos de cuentas financieras disponibles.
///
/// Define los métodos de pago y tipos de cuentas soportados por el sistema
/// de control financiero.
enum AccountType {
  /// Cuenta de efectivo físico disponible en caja
  cash('cash', 'Efectivo'),

  /// Cuenta bancaria para transferencias y pagos electrónicos
  bank('bank', 'Cuenta Bancaria');

  const AccountType(this.value, this.displayName);

  /// Valor interno usado en base de datos y lógica
  final String value;

  /// Nombre para mostrar en la interfaz de usuario
  final String displayName;

  /// Crea un AccountType desde un valor string.
  ///
  /// Retorna AccountType.cash si el valor no es reconocido.
  static AccountType fromValue(String value) {
    return AccountType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AccountType.cash,
    );
  }
}
