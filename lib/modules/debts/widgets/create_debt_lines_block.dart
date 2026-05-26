import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Bloque “Productos fiados”: título + lista o vacío.
class CreateDebtLinesBlock extends GetView<CreateDebtController> {
  const CreateDebtLinesBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CreateDebtSectionTitle(
          title: 'Productos fiados',
          subtitle: 'Solo productos configurables con presentación de venta',
          uppercaseTitle: true,
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.lines.isEmpty) {
            return const CreateDebtEmptyLinesPlaceholder();
          }
          return Container(
            constraints: BoxConstraints(maxHeight: 260),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              children: [
                for (var i = 0; i < controller.lines.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CreateDebtDraftLineCard(
                      line: controller.lines[i],
                      indexLabel: '${i + 1}',
                      onDelete: () => controller.removeLineAt(i),
                    ),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Agregar producto',
          icon: Icons.add_circle_outline,
          color: AppDesignColors.primary,
          onPressed: showCreateDebtAddLineDialog,
        ),
      ],
    );
  }
}
