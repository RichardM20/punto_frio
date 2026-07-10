import 'package:punto_frio_donde_angel/core/auth/app_permission.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';

/// Capacidades derivadas del [AppRole] y permisos granulares en sesión.
class RoleCapabilities {
  const RoleCapabilities(this.role, {Set<AppPermission>? grantedPermissions})
    : _granted = grantedPermissions;

  final AppRole role;
  final Set<AppPermission>? _granted;

  bool get isOwner => role == AppRole.owner;

  bool get isAssistant => role == AppRole.assistant;

  bool _has(AppPermission permission) {
    final granted =
        _granted ??
        (isAssistant
            ? AppPermission.defaultAssistantPermissions()
            : const <AppPermission>{});
    return granted.contains(permission);
  }

  bool get canCreateProducts => _has(AppPermission.createProducts);

  bool get canEditProducts => _has(AppPermission.editProducts);

  bool get canDeleteProducts => _has(AppPermission.deleteProducts);

  bool get canViewWeekSummary => _has(AppPermission.viewWeekSummary);

  bool get canViewInventoryPeriod => _has(AppPermission.viewInventoryPeriod);

  bool get canManageFinancialAccounts =>
      _has(AppPermission.manageFinancialAccounts);

  bool get canManageCashShift => _has(AppPermission.manageCashShift);

  bool get canAccessSuppliers => _has(AppPermission.accessSuppliers);

  bool get canAccessOperationalExpenses =>
      _has(AppPermission.accessOperationalExpenses);

  bool get canRegisterPurchases => _has(AppPermission.registerPurchases);

  bool get canCreateAssistants => _has(AppPermission.createAssistants);

  bool get canOperateSalesAndDebts => _has(AppPermission.operateSalesAndDebts);

  bool get canViewInventory => _has(AppPermission.viewInventory);

  bool get canAccessDailyLending => _has(AppPermission.accessDailyLending);

  /// Extractos trimestrales (PDF ventas y compras).
  bool get canAccessQuarterExtracts =>
      _has(AppPermission.accessQuarterExtracts);
}

/// Capacidades según [role] y permisos en sesión.
RoleCapabilities capabilitiesForRole(
  AppRole? role, {
  Map<String, bool>? permissions,
}) {
  if (role != null) {
    final granted = AppPermission.resolveEffectiveForRole(
      role: role,
      stored: permissions ?? const {},
    );
    return RoleCapabilities(role, grantedPermissions: granted);
  }

  final session = UserSessionStorageService.instance;
  if (session.userId.isNotEmpty) {
    return capabilitiesForRole(session.role, permissions: session.permissions);
  }
  return RoleCapabilities(
    AppRole.assistant,
    grantedPermissions: AppPermission.defaultAssistantPermissions(),
  );
}
