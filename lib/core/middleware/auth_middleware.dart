import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
// Importa tus rutas
// import 'package:tu_app/routes/app_pages.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final isLoggedIn = UserSessionStorageService.instance.userId.isNotEmpty;

    // CASO 1: El usuario NO está logueado e intenta entrar a una ruta protegida
    if (!isLoggedIn && route != Routes.LOGIN && route != Routes.REGISTER) {
      return const RouteSettings(name: Routes.LOGIN);
    }

    // CASO 2: El usuario SÍ está logueado e intenta ir al Login o Registro
    // Esto es lo que necesitas para que al abrir la app se vaya al Home
    if (isLoggedIn &&
        (route == Routes.LOGIN || route == Routes.INITIAL)) {
      return const RouteSettings(name: Routes.HOME);
    }

    if (isLoggedIn && route == Routes.REGISTER) {
      return const RouteSettings(name: Routes.HOME);
    }

    if (!isLoggedIn && route == Routes.REGISTER) {
      return null;
    }

    // En cualquier otro caso, dejar pasar
    return null;
  }
}
