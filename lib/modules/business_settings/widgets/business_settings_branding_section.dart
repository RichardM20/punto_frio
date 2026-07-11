import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/constants/business_branding_constants.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/controllers/business_settings_controller.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_section_header.dart';

/// Sección de nombre del negocio en configuración.
class BusinessSettingsBrandingSection extends GetView<BusinessSettingsController> {
  const BusinessSettingsBrandingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BusinessSettingsSectionHeader(
          title: 'Negocio',
          subtitle: 'Nombre que se muestra en la pantalla principal de Inventario.',
        ),
        const SizedBox(height: 16),
        IgnorePointer(
          ignoring: !controller.isOwner,
          child: Opacity(
            opacity: controller.isOwner ? 1 : 0.72,
            child: CustomTextField(
              controller: controller.nameController,
              labelText: 'Nombre en la app',
              maxLength: kMaxBusinessDisplayNameLength,
            ),
          ),
        ),
        if (!controller.isOwner) ...[
          const SizedBox(height: 8),
          Text(
            'Solo el dueño puede editar este nombre.',
            style: AppDesignTextStyles.regularInter13(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
