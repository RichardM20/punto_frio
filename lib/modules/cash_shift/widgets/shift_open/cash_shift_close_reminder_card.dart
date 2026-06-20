import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_close_reminder_controller.dart';

/// Tarjeta de configuración del recordatorio diario (Stitch 07).
class CashShiftCloseReminderCard extends StatelessWidget {
  const CashShiftCloseReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CashCloseReminderController>()) {
      return const SizedBox.shrink();
    }

    final reminder = CashCloseReminderController.to;
    if (!reminder.isOwner) return const SizedBox.shrink();

    return Obx(() {
      final isLoading = reminder.isLoading.value;
      final isSaving = reminder.isSaving.value;
      final isEnabled = reminder.enabled.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppDesignColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppDesignColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recordatorio de cierre',
              style: AppDesignTextStyles.semiboldInter16(
                AppDesignColors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            IconTitleSwitchRow(
              leadingIcon: Icons.notifications_active_outlined,
              iconColor: AppDesignColors.primary,
              iconCircleColor: AppDesignColors.primaryExtraLight,
              title: 'Aviso diario',
              subtitle: kIsWeb
                  ? 'En web verás un banner en inventario a la hora indicada.'
                  : 'Notificación en el celular si el turno sigue abierto.',
              value: isEnabled,
              onChanged: isLoading || isSaving
                  ? null
                  : (value) => reminder.setEnabled(value),
            ),
            if (isEnabled) ...[
              const SizedBox(height: 12),
              Material(
                color: AppDesignColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: isLoading || isSaving
                      ? null
                      : () => reminder.pickTime(context),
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
                                reminder.formattedTime,
                                style: AppDesignTextStyles.regularInter13(
                                  AppDesignColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSaving)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppDesignColors.primary,
                            ),
                          )
                        else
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
      );
    });
  }
}
