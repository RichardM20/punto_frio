import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class BuildSelectedTemp extends GetView<SalesController> {
  const BuildSelectedTemp({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Obx(
          () => Container(
            width: context.width - 32,
            constraints: BoxConstraints(maxWidth: 450),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 5,
              children: [
                Text('Temperatura:'),
                Row(
                  spacing: 5,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChoiceChip(
                      label: Text(Temperature.cold.label),
                      selected:
                          controller.selectedTemp.value == Temperature.cold,
                      onSelected: (_) =>
                          controller.selectedTemp.value = Temperature.cold,
                    ),
                    const Text('O'),

                    ChoiceChip(
                      label: Text(Temperature.ambient.label),
                      selected:
                          controller.selectedTemp.value == Temperature.ambient,
                      onSelected: (_) =>
                          controller.selectedTemp.value = Temperature.ambient,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
