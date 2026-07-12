import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

/// Panel lateral de acciones en configuración (escritorio ancho).
class BusinessSettingsActionsPanel extends GetView<BusinessSettingsController> {
  const BusinessSettingsActionsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Acciones',
            style: AppDesignTextStyles.semiboldInter16(),
          ),
          const SizedBox(height: 6),
          Text(
            'Los cambios se aplican al guardar la configuración.',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          if (controller.isOwner) ...[
            const SizedBox(height: 20),
            const BusinessSettingsSaveButton(),
          ],
          const SizedBox(height: 12),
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
