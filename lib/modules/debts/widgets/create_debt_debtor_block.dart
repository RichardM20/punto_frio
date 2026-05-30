import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Selector de deudor con [CustomDropdownHideUnderline] y acceso a “nuevo deudor”.
class CreateDebtDebtorBlock extends GetView<CreateDebtController> {
  const CreateDebtDebtorBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CreateDebtSectionTitle(
          title: 'Deudor',
          subtitle: 'Selecciona el cliente que solicita el crédito',
          uppercaseTitle: true,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Obx(() {
                final debtors = controller.debtors;
                if (debtors.isEmpty) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppDesignColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppDesignColors.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Text(
                        'No hay deudores. Pulsa + para crear el primero.',
                        style: AppDesignTextStyles.regularInter14(
                          AppDesignColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }
                final ids = debtors.map((e) => e.id).toSet();
                final raw = controller.selectedDebtorId.value.trim();
                final initial = raw.isNotEmpty && ids.contains(raw)
                    ? raw
                    : null;
                return CustomDropdownHideUnderline<String>(
                  label: 'Deudor',
                  showDecorationLabel: false,
                  hintText: 'Seleccionar deudor…',
                  borderRadius: 12,
                  height: 50,
                  prefixIcon: Icon(
                    Icons.person_search_outlined,
                    size: 20,
                    color: AppDesignColors.outline,
                  ),
                  initialValue: initial,
                  items: debtors
                      .map(
                        (d) => DropdownMenuItem<String>(
                          value: d.id,
                          child: Text(d.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => controller.selectedDebtorId.value = v ?? '',
                );
              }),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: 'Nuevo deudor',
              child: SizedBox(
                width: 55,
                height: 55,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: AppDesignColors.primary,
                    foregroundColor: AppDesignColors.onPrimary,
                    elevation: 1,
                    shadowColor: AppDesignColors.onSurface.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: showCreateDebtNewDebtorDialog,
                  child: Icon(
                    Icons.person_add_outlined,
                    color: AppDesignColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
        Obx(() {
          final id = controller.selectedDebtorId.value;
          if (id.isEmpty) return const SizedBox.shrink();
          DebtorModel? d;
          for (final x in controller.debtors) {
            if (x.id == id) {
              d = x;
              break;
            }
          }
          if (d == null || d.phone.trim().isEmpty) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              d.phone,
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          );
        }),
      ],
    );
  }
}
