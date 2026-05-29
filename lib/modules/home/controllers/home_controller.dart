import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart' show SalesPage;

/// Controlador para manejar la navegación principal de la app
class HomeController extends GetxController {
  static HomeController get to => Get.find<HomeController>();

  // Índice de la pestaña seleccionada
  final RxInt currentIndex = 0.obs;

  /// Cambia la pantalla activa del shell (`0` inventario … `3` compras).
  void changeToScreen(int screenIndex) {
    LoggerService.debug('HomeController', 'Cambiando a pantalla: $screenIndex');
    if (screenIndex == 2) {
      Get.to(() => const SalesPage());
      return;
    }
    currentIndex.value = screenIndex;
  }
}
