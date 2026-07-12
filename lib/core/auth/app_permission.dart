import 'package:punto_frio_donde_angel/core/auth/app_role.dart';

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
  viewInventoryPeriod('view_inventory_period'),
  createAssistants('create_assistants'),
  accessDailyLending('access_daily_lending'),
  accessQuarterExtracts('access_quarter_extracts');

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
    AppPermission.viewInventoryPeriod => 'Arqueo de inventario',
    AppPermission.createAssistants => 'Gestionar ayudantes',
    AppPermission.accessDailyLending => 'Cobra diarios',
    AppPermission.accessQuarterExtracts => 'Extractos',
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
    AppPermission.viewWeekSummary ||
    AppPermission.viewInventoryPeriod ||
    AppPermission.accessQuarterExtracts => 'Finanzas',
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

  /// Todos los permisos del catálogo (dueño en Firestore).
  static Set<AppPermission> fullPermissions() => AppPermission.values.toSet();

  /// Mapa Firestore con todos los permisos en `true` (dueño).
  static Map<String, bool> ownerFirestoreMap() =>
      toFirestoreMap(fullPermissions());

  /// Resuelve permisos efectivos: mapa vacío → defaults legacy.
  static Set<AppPermission> resolveEffective({
    required Map<String, bool> stored,
  }) {
    if (stored.isEmpty) return defaultAssistantPermissions();
    return fromFirestoreMap(stored);
  }

  /// Permisos efectivos según rol y mapa persistido en Firestore.
  static Set<AppPermission> resolveEffectiveForRole({
    required AppRole role,
    required Map<String, bool> stored,
  }) {
    if (stored.isEmpty) {
      return role == AppRole.assistant
          ? defaultAssistantPermissions()
          : const {};
    }
    return fromFirestoreMap(stored);
  }

  /// `true` si Firestore aún no tiene el mapa completo de permisos del catálogo.
  static bool storedNeedsBootstrap(Map<String, bool> stored) {
    if (stored.isEmpty) return true;
    for (final p in AppPermission.values) {
      if (!stored.containsKey(p.firestoreKey)) return true;
    }
    return false;
  }

  /// Mapa listo para persistir: vacío/incompleto → defaults legacy; incompleto conserva valores.
  static Map<String, bool> bootstrapFirestoreMap(Map<String, bool> stored) {
    if (stored.isEmpty) {
      return toFirestoreMap(defaultAssistantPermissions());
    }
    final out = toFirestoreMap(const {});
    for (final entry in stored.entries) {
      final permission = fromFirestoreKey(entry.key);
      if (permission == null) continue;
      out[entry.key] = entry.value;
    }
    for (final p in defaultAssistantPermissions()) {
      out.putIfAbsent(p.firestoreKey, () => true);
    }
    return out;
  }

  /// Mapa bootstrap según rol (dueño: todos `true`; ayudante: defaults legacy).
  static Map<String, bool> bootstrapFirestoreMapForRole({
    required AppRole role,
    required Map<String, bool> stored,
  }) {
    if (role == AppRole.owner) {
      return ownerFirestoreMap();
    }
    return bootstrapFirestoreMap(stored);
  }
}
