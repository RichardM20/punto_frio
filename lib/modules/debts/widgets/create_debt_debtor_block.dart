import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_dialogs.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_section_title.dart';

/// Selector de deudor con [CustomDropdownHideUnderline] y acceso a “nuevo deudor”.
class CreateDebtDebtorBlock extends GetView<CreateDebtController> {
  const CreateDebtDebtorBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CreateDebtSectionTitle(
          title: 'Deudor',
          subtitle: 'Quién queda debiendo el fiado',
        ),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Obx(() {
                    final debtors = controller.debtors;
                    if (debtors.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'No hay deudores. Pulsa + para crear el primero.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    final ids = debtors.map((e) => e.id).toSet();
                    final raw = controller.selectedDebtorId.value.trim();
                    final initial =
                        raw.isNotEmpty && ids.contains(raw) ? raw : null;
                    return CustomDropdownHideUnderline<String>(
                      label: 'Deudor',
                      initialValue: initial,
                      items: debtors
                          .map(
                            (d) => DropdownMenuItem<String>(
                              value: d.id,
                              child: Text(
                                d.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          controller.selectedDebtorId.value = v ?? '',
                    );
                  }),
                ),
                IconButton(
                  icon: const Icon(Icons.person_add_outlined),
                  tooltip: 'Nuevo deudor',
                  onPressed: () =>
                      showCreateDebtNewDebtorDialog(context, controller),
                ),
              ],
            ),
          ),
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
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          );
        }),
      ],
    );
  }
}
