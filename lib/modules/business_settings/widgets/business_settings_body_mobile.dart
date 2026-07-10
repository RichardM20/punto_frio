import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/controllers/business_settings_controller.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_branding_section.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_cash_reminder_section.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_logout_section.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_save_button.dart';

/// Cuerpo móvil de [BusinessSettingsPage].
class BusinessSettingsBodyMobile extends GetView<BusinessSettingsController> {
  const BusinessSettingsBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BusinessSettingsBrandingSection(),
            if (controller.isOwner) ...[
              const SizedBox(height: 28),
              const BusinessSettingsCashReminderSection(),
              const SizedBox(height: 28),
              const BusinessSettingsSaveButton(),
            ],
            const SizedBox(height: 28),
            const BusinessSettingsLogoutSection(),
          ],
        ),
      );
    });
  }
}
