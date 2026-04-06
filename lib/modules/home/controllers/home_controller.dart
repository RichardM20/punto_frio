import 'package:get/get.dart';

/// Controlador para manejar la navegación principal de la app
class HomeController extends GetxController {
  // Índice de la pestaña seleccionada
  final RxInt currentIndex = 0.obs;

  /// Cambia el índice de la pestaña activa del `BottomNavigationBar`.
  void changeIndex(int index) {
    currentIndex.value = index;
  }
}
