import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Bloquea rutas que exigen uno de [allowedRoles].
class RoleMiddleware extends GetMiddleware {
  RoleMiddleware({required this.allowedRoles});

  final List<AppRole> allowedRoles;

  @override
  RouteSettings? redirect(String? route) {
    final role = UserSessionStorageService.instance.role;
    if (role == null || !allowedRoles.contains(role)) {
      CustomSnackbar.showFailure(
        const PermissionFailure('No tienes permiso para acceder a esta sección.'),
      );
      return const RouteSettings(name: Routes.HOME);
    }
    return null;
  }
}

/// Atajo: solo dueño.
RoleMiddleware get ownerOnlyMiddleware =>
    RoleMiddleware(allowedRoles: const [AppRole.owner]);
