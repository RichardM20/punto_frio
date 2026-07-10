import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/controllers/business_settings_controller.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_section_header.dart';

/// Sección de recordatorio de cierre de caja en configuración.
class BusinessSettingsCashReminderSection
    extends GetView<BusinessSettingsController> {
  const BusinessSettingsCashReminderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isEnabled = controller.reminderEnabled.value;
      final usesWideLayout = PlatformLayout.usesWideLayoutForContext(context);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BusinessSettingsSectionHeader(
            title: 'Caja',
            subtitle:
                'Aviso diario si el turno sigue abierto a la hora configurada.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppDesignColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppDesignColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IconTitleSwitchRow(
                  leadingIcon: Icons.notifications_active_outlined,
                  iconColor: AppDesignColors.primary,
                  iconCircleColor: AppDesignColors.primaryExtraLight,
                  title: 'Recordatorio de cierre',
                  subtitle: usesWideLayout
                      ? 'Banner en Inventario a la hora indicada.'
                      : 'Notificación en el celular si el turno sigue abierto.',
                  value: isEnabled,
                  onChanged: controller.isSaving.value
                      ? null
                      : controller.setReminderEnabled,
                ),
                if (isEnabled) ...[
                  const SizedBox(height: 12),
                  Material(
                    color: AppDesignColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: controller.isSaving.value
                          ? null
                          : () => controller.pickReminderTime(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              color: AppDesignColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hora del aviso',
                                    style: AppDesignTextStyles.semiboldInter14(
                                      AppDesignColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    controller.formattedReminderTime,
                                    style: AppDesignTextStyles.regularInter13(
                                      AppDesignColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppDesignColors.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }
}
