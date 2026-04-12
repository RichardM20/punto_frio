import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Controlador para manejar la navegación principal de la app
class HomeController extends GetxController {
  static HomeController get to => Get.find<HomeController>();

  // Índice de la pestaña seleccionada
  final RxInt currentIndex = 0.obs;

  /// Cambia el índice de la pestaña activa del `BottomNavigationBar`.
  void changeIndex(int index) {
    LoggerService.debug('HomeController', 'Cambiando a pestaña: $index');
    currentIndex.value = index;
  }
}
