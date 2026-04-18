import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';

/// Barra inferior: total pactado, líneas y confirmación.
class CreateDebtSummaryBar extends GetView<CreateDebtController> {
  const CreateDebtSummaryBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Obx(() {
      final n = controller.lines.length;
      final total = controller.draftTotalCop;
      final canSubmit = controller.canSubmitDraft;

      return Material(
        elevation: 10,
        color: cs.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total pactado',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            n == 0
                                ? 'Sin líneas'
                                : '$n ${n == 1 ? 'línea' : 'líneas'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      total.toCOP,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.primary,
                      ),
                    ),
                  ],
                ),
                if (!canSubmit && n > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Selecciona un deudor para confirmar.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.error,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Confirmar fiado',
                  icon: Icons.check_circle_outline,
                  onPressed: canSubmit
                      ? () async {
                          final id = await controller.submitDebt();
                          if (id != null && context.mounted) {
                            Get.back<void>();
                            Get.toNamed<void>(Routes.debtDetailPath(id));
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
