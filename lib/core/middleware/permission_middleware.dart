import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Bloquea rutas que exigen uno de [allowedPermissions].
class PermissionMiddleware extends GetMiddleware {
  PermissionMiddleware({required this.allowedPermissions});

  final List<AppPermission> allowedPermissions;

  @override
  RouteSettings? redirect(String? route) {
    final auth = AuthorizationService.instance;
    final allowed = allowedPermissions.any(auth.hasPermission);
    if (!allowed) {
      CustomSnackbar.showFailure(
        const PermissionFailure(
          'No tienes permiso para acceder a esta sección.',
        ),
      );
      return const RouteSettings(name: Routes.HOME);
    }
    return null;
  }
}

/// Atajo: módulo Cobra diarios.
PermissionMiddleware get dailyLendingMiddleware => PermissionMiddleware(
  allowedPermissions: const [AppPermission.accessDailyLending],
);

/// Atajo: extractos trimestrales PDF.
PermissionMiddleware get quarterExtractsMiddleware => PermissionMiddleware(
  allowedPermissions: const [AppPermission.accessQuarterExtracts],
);
