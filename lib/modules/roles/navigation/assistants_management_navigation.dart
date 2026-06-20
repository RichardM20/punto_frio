import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Navega a la gestión de ayudantes (asignación de caja menor).
Future<void> openAssistantsManagementPage() async {
  await Get.toNamed(Routes.ASSISTANTS_MANAGEMENT);
}
