import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/constants/business_branding_constants.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/services/user_session_storage_service.dart';
import 'package:punto_frio_donde_angel/data/repositories/auth/user_profile_repository.dart';

/// Nombre del negocio mostrado en el AppBar de Inventario (desde `users/{dueño}`).
class BusinessBrandingService {
  BusinessBrandingService._();

  static final BusinessBrandingService instance = BusinessBrandingService._();

  final RxString _businessDisplayName = ''.obs;

  /// Valor crudo en Firestore (puede estar vacío).
  String get storedBusinessDisplayName => _businessDisplayName.value.trim();

  /// Nombre para UI con fallback al valor por defecto.
  String get displayName {
    final trimmed = _businessDisplayName.value.trim();
    return trimmed.isEmpty ? kDefaultBusinessDisplayName : trimmed;
  }

  /// Observable para `Obx` en el AppBar.
  RxString get displayNameRx => _businessDisplayName;

  /// Lee `business_display_name` del dueño del negocio activo.
  Future<void> loadFromOwnerProfile({
    UserProfileRepository? userProfileRepository,
  }) async {
    final session = UserSessionStorageService.instance;
    final ownerUid = session.businessUserId;
    if (ownerUid.isEmpty) {
      _businessDisplayName.value = '';
      return;
    }

    final repo = userProfileRepository ?? Get.find<UserProfileRepository>();
    final profile = await repo.getProfile(ownerUid);
    _businessDisplayName.value = profile?.businessDisplayName ?? '';
  }

  /// Persiste y actualiza el nombre (solo dueño).
  Future<void> updateAndPersist(
    String name, {
    UserProfileRepository? userProfileRepository,
  }) async {
    final session = UserSessionStorageService.instance;
    if (session.role != AppRole.owner) {
      throw const PermissionFailure(
        'Solo el dueño puede cambiar el nombre del negocio.',
      );
    }

    final ownerUid = session.userId.trim();
    if (ownerUid.isEmpty) {
      throw const ValidationFailure('Sesión no válida.');
    }

    final repo = userProfileRepository ?? Get.find<UserProfileRepository>();
    final updated = await repo.updateBusinessDisplayName(
      ownerUid: ownerUid,
      businessDisplayName: name,
    );
    _businessDisplayName.value = updated.businessDisplayName;
  }

  void clear() {
    _businessDisplayName.value = '';
  }
}
