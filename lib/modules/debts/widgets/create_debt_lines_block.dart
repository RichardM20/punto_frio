import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_draft_line_card.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_empty_lines_placeholder.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/create_debt_section_title.dart';

/// Bloque “Productos fiados”: título + lista o vacío.
class CreateDebtLinesBlock extends GetView<CreateDebtController> {
  const CreateDebtLinesBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CreateDebtSectionTitle(
          title: 'Productos fiados',
          subtitle: 'Cantidad, presentación y precio pactado por unidad',
        ),
        const SizedBox(height: 8),
        Obx(() {
          if (controller.lines.isEmpty) {
            return const CreateDebtEmptyLinesPlaceholder();
          }
          return Column(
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
          );
        }),
      ],
    );
  }
}
