import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Sección para cerrar sesión desde configuración.
class BusinessSettingsLogoutSection extends GetView<BusinessSettingsController> {
  const BusinessSettingsLogoutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BusinessSettingsSectionHeader(
            title: 'Cuenta',
            subtitle: 'Salir de la app en este dispositivo.',
          ),
          const SizedBox(height: 16),
          OutlinedPrimaryButton(
            label: 'Cerrar sesión',
            icon: Icons.logout_outlined,
            color: AppDesignColors.error,
            isLoading: controller.isSaving.value,
            onPressed: controller.isSaving.value
                ? null
                : () async {
                    await AuthController.to.logout();
                    Get.offAllNamed(Routes.LOGIN);
                  },
          ),
        ],
      ),
    );
  }
}
