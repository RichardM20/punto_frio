import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_close_reminder_controller.dart';

/// Banner de recordatorio en inventario (Stitch 14 — web; también útil en móvil).
class CashShiftReminderBanner extends StatelessWidget {
  const CashShiftReminderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CashCloseReminderController>()) {
      return const SizedBox.shrink();
    }

    final reminder = CashCloseReminderController.to;
    final caps = AuthorizationService.instance.capabilities;
    if (!caps.canManageCashShift) return const SizedBox.shrink();

    return Obx(() {
      if (!reminder.shouldShowInventoryBanner) {
        return const SizedBox.shrink();
      }

      final isOverdue = reminder.isOverdueBanner;
      final overdueDate = reminder.overdueDateLabel;
      final backgroundColor = isOverdue
          ? AppDesignColors.errorSurface
          : AppDesignColors.warningSurface;
      final foregroundColor = isOverdue
          ? AppDesignColors.error
          : AppDesignColors.onWarning;
      final title = isOverdue
          ? 'Cierre pendiente del $overdueDate'
          : 'Es hora de cerrar la caja';
      final message = isOverdue
          ? 'Debes cerrar el turno anterior antes de seguir operando.'
          : 'Tienes un turno abierto. Revisa el arqueo y cierra la caja del día.';

      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: kIsWeb ? 24 : 12,
          vertical: 4,
        ),
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: () => Get.toNamed(Routes.CASH_SHIFT),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      spacing: 4,
                      children: [
                        Icon(
                          isOverdue
                              ? Icons.error_outline
                              : Icons.warning_amber_rounded,
                          color: foregroundColor,
                          size: 22,
                        ),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: AppDesignTextStyles.semiboldInter14(
                                  foregroundColor,
                                ),
                              ),
                              Text(
                                message,
                                style: AppDesignTextStyles.regularInter11(
                                  foregroundColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: foregroundColor),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
