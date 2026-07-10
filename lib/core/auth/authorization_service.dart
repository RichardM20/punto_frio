import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/auth/app_permission.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';

/// Acceso a rol y capacidades de la sesión actual (singleton).
class AuthorizationService {
  AuthorizationService._();

  static final AuthorizationService instance = AuthorizationService._();

  /// Incrementa al actualizar permisos/rol en sesión; enlazar con [Obx] en UI.
  final RxInt sessionRevision = 0.obs;

  UserSessionStorageService get _session => UserSessionStorageService.instance;

  AppRole? get currentRole => _session.role;

  RoleCapabilities get capabilities =>
      capabilitiesForRole(_session.role, permissions: _session.permissions);

  void notifySessionUpdated() {
    sessionRevision.value++;
  }

  bool hasPermission(AppPermission permission) {
    final caps = capabilities;
    return switch (permission) {
      AppPermission.viewInventory => caps.canViewInventory,
      AppPermission.operateSalesAndDebts => caps.canOperateSalesAndDebts,
      AppPermission.manageCashShift => caps.canManageCashShift,
      AppPermission.createProducts => caps.canCreateProducts,
      AppPermission.editProducts => caps.canEditProducts,
      AppPermission.deleteProducts => caps.canDeleteProducts,
      AppPermission.manageFinancialAccounts => caps.canManageFinancialAccounts,
      AppPermission.registerPurchases => caps.canRegisterPurchases,
      AppPermission.accessSuppliers => caps.canAccessSuppliers,
      AppPermission.accessOperationalExpenses =>
        caps.canAccessOperationalExpenses,
      AppPermission.viewWeekSummary => caps.canViewWeekSummary,
      AppPermission.viewInventoryPeriod => caps.canViewInventoryPeriod,
      AppPermission.createAssistants => caps.canCreateAssistants,
      AppPermission.accessDailyLending => caps.canAccessDailyLending,
      AppPermission.accessQuarterExtracts => caps.canAccessQuarterExtracts,
    };
  }

  bool get isLoggedIn => _session.userId.isNotEmpty;

  bool get isOwner => capabilities.isOwner;

  /// Exige [predicate]; lanza [StateError] para cortar flujos en controladores.
  void require(
    bool predicate, {
    String message = 'No tienes permiso para esta acción.',
  }) {
    if (!predicate) {
      throw StateError(message);
    }
  }

  void requireOwner({
    String message = 'Solo el dueño puede realizar esta acción.',
  }) {
    require(isOwner, message: message);
  }
}
