import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';

/// Capacidades derivadas del [AppRole] activo en sesión.
///
/// Centraliza permisos para UI, middleware y validaciones en controladores.
class RoleCapabilities {
  const RoleCapabilities(this.role);

  final AppRole role;

  bool get isOwner => role == AppRole.owner;

  bool get isAssistant => role == AppRole.assistant;

  /// Alta de productos y presentaciones.
  bool get canCreateProducts => isOwner;

  /// Edición de productos y presentaciones.
  bool get canEditProducts => isOwner;

  /// Eliminación de productos y presentaciones.
  bool get canDeleteProducts => isOwner;

  /// Dashboard «Semana a semana» y métricas de utilidad.
  bool get canViewWeekSummary => isOwner;

  /// Crear/eliminar cuentas, transferencias e ingresos externos.
  bool get canManageFinancialAccounts => isOwner;

  /// Abrir/cerrar turno de caja y arqueo (dueño y ayudante).
  bool get canManageCashShift => canOperateSalesAndDebts;

  /// Módulo proveedores y movimientos de saldo con proveedor.
  bool get canAccessSuppliers => isOwner;

  /// Gastos operativos.
  bool get canAccessOperationalExpenses => isOwner;

  /// Registrar compras / surtido.
  bool get canRegisterPurchases => isOwner;

  /// Crear cuentas de ayudante desde la app.
  bool get canCreateAssistants => isOwner;

  /// Inventario, ventas, fiados y abonos.
  bool get canOperateSalesAndDebts => true;

  /// Lectura de inventario y listado de productos.
  bool get canViewInventory => true;
}

/// Capacidades según [role]. Sin rol en memoria: dueño si hay sesión legacy (uid guardado).
RoleCapabilities capabilitiesForRole(AppRole? role) {
  if (role != null) return RoleCapabilities(role);

  final hasLegacySession = UserSessionStorageService.instance.userId.isNotEmpty;
  if (hasLegacySession) {
    return const RoleCapabilities(AppRole.owner);
  }
  return const RoleCapabilities(AppRole.assistant);
}
