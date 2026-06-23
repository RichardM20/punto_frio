/// Permisos granulares por usuario (Firestore `users/{uid}.permissions`).
enum AppPermission {
  viewInventory('view_inventory'),
  operateSalesAndDebts('operate_sales_and_debts'),
  manageCashShift('manage_cash_shift'),
  createProducts('create_products'),
  editProducts('edit_products'),
  deleteProducts('delete_products'),
  manageFinancialAccounts('manage_financial_accounts'),
  registerPurchases('register_purchases'),
  accessSuppliers('access_suppliers'),
  accessOperationalExpenses('access_operational_expenses'),
  viewWeekSummary('view_week_summary'),
  createAssistants('create_assistants'),
  accessDailyLending('access_daily_lending');

  const AppPermission(this.firestoreKey);

  final String firestoreKey;

  /// Etiqueta corta para switches en gestión de ayudantes.
  String get label => switch (this) {
    AppPermission.viewInventory => 'Ver inventario',
    AppPermission.operateSalesAndDebts => 'Ventas y fiados',
    AppPermission.manageCashShift => 'Cierre de caja',
    AppPermission.createProducts => 'Crear productos',
    AppPermission.editProducts => 'Editar productos',
    AppPermission.deleteProducts => 'Eliminar productos',
    AppPermission.manageFinancialAccounts => 'Gestionar cuentas',
    AppPermission.registerPurchases => 'Registrar compras',
    AppPermission.accessSuppliers => 'Proveedores',
    AppPermission.accessOperationalExpenses => 'Gastos operativos',
    AppPermission.viewWeekSummary => 'Semana a semana',
    AppPermission.createAssistants => 'Gestionar ayudantes',
    AppPermission.accessDailyLending => 'Cobra diarios',
  };

  /// Agrupación visual en la UI de permisos del dueño.
  String get groupLabel => switch (this) {
    AppPermission.viewInventory ||
    AppPermission.operateSalesAndDebts ||
    AppPermission.manageCashShift ||
    AppPermission.accessDailyLending => 'Operación',
    AppPermission.createProducts ||
    AppPermission.editProducts ||
    AppPermission.deleteProducts => 'Inventario',
    AppPermission.manageFinancialAccounts ||
    AppPermission.registerPurchases ||
    AppPermission.accessSuppliers ||
    AppPermission.accessOperationalExpenses ||
    AppPermission.viewWeekSummary => 'Finanzas',
    AppPermission.createAssistants => 'Administración',
  };

  static AppPermission? fromFirestoreKey(String? key) {
    final trimmed = key?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    for (final p in AppPermission.values) {
      if (p.firestoreKey == trimmed) return p;
    }
    return null;
  }

  /// Mapa Firestore → conjunto de permisos activos.
  static Set<AppPermission> fromFirestoreMap(Map<String, dynamic>? raw) {
    if (raw == null || raw.isEmpty) return {};
    final out = <AppPermission>{};
    for (final entry in raw.entries) {
      final permission = fromFirestoreKey(entry.key);
      if (permission == null) continue;
      if (entry.value == true) out.add(permission);
    }
    return out;
  }

  /// Conjunto → mapa para persistir en Firestore.
  static Map<String, bool> toFirestoreMap(Set<AppPermission> granted) {
    return {
      for (final p in AppPermission.values) p.firestoreKey: granted.contains(p),
    };
  }

  /// Defaults para ayudantes nuevos o sin campo `permissions` (paridad con matriz legacy).
  static Set<AppPermission> defaultAssistantPermissions() => {
    AppPermission.viewInventory,
    AppPermission.operateSalesAndDebts,
    AppPermission.manageCashShift,
  };

  /// Resuelve permisos efectivos: mapa vacío → defaults legacy.
  static Set<AppPermission> resolveEffective({
    required Map<String, bool> stored,
  }) {
    if (stored.isEmpty) return defaultAssistantPermissions();
    return fromFirestoreMap(stored);
  }
}
