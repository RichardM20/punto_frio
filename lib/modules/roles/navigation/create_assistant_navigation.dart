import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Abre el formulario de alta de ayudante y muestra feedback en la pantalla anterior.
Future<void> openCreateAssistantPage() async {
  final created = await Get.toNamed(Routes.CREATE_ASSISTANT);
  if (created == true) {
    CustomSnackbar.showSuccess(
      title: 'Ayudante creado',
      message: 'La cuenta quedó lista para iniciar sesión.',
    );
  }
}
