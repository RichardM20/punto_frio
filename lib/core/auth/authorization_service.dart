import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';

/// Acceso a rol y capacidades de la sesión actual (singleton).
class AuthorizationService {
  AuthorizationService._();

  static final AuthorizationService instance = AuthorizationService._();

  UserSessionStorageService get _session => UserSessionStorageService.instance;

  AppRole? get currentRole => _session.role;

  RoleCapabilities get capabilities =>
      capabilitiesForRole(_session.role);

  bool get isLoggedIn => _session.userId.isNotEmpty;

  bool get isOwner => capabilities.isOwner;

  /// Exige [predicate]; lanza [StateError] para cortar flujos en controladores.
  void require(bool predicate, {String message = 'No tienes permiso para esta acción.'}) {
    if (!predicate) {
      throw StateError(message);
    }
  }

  void requireOwner({String message = 'Solo el dueño puede realizar esta acción.'}) {
    require(isOwner, message: message);
  }
}
