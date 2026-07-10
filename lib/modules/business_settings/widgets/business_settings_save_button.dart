import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/controllers/business_settings_controller.dart';

/// Botón principal para guardar la configuración del negocio.
class BusinessSettingsSaveButton extends GetView<BusinessSettingsController> {
  const BusinessSettingsSaveButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PrimaryButton(
        label: 'Guardar configuración',
        icon: Icons.save_outlined,
        color: AppDesignColors.primary,
        isLoading: controller.isSaving.value,
        onPressed: controller.isSaving.value ? null : controller.save,
      ),
    );
  }
}
