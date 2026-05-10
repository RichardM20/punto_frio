/// Categoría estable de gasto operativo (valor persistido en Firestore).
enum OperationalExpenseCategory {
  utilities('utilities', 'Servicios públicos'),
  transport('transport', 'Transporte'),
  equipmentMaintenance('equipment_maintenance', 'Mantenimiento de equipo'),
  suppliesDisposable('supplies_disposable', 'Insumos / desechables'),
  other('other', 'Otros');

  const OperationalExpenseCategory(this.firestoreValue, this.label);

  final String firestoreValue;
  final String label;

  static OperationalExpenseCategory fromFirestoreValue(String? raw) {
    final v = raw?.trim() ?? '';
    for (final e in OperationalExpenseCategory.values) {
      if (e.firestoreValue == v) return e;
    }
    return OperationalExpenseCategory.other;
  }
}
