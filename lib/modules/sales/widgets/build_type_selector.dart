import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class BuildTypeSelector extends GetView<SalesController> {
  const BuildTypeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: Colors.white,
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _filterChip(UnitType.unit.label, UnitType.unit),
            _filterChip(
              '${UnitType.sixpack.label} (x${UnitType.sixpack.multiplier})',
              UnitType.sixpack,
            ),
            _filterChip(
              '${UnitType.box.label} (x${UnitType.box.multiplier})',
              UnitType.box,
            ),
          ],
        ),
      ),
    );
  }

  /// Botón individual para el tipo de venta
  Widget _filterChip(String label, UnitType value) {
    return FilterChip(
      label: Text(label, style: TextStyle(color: Colors.black87)),
      selected: controller.selectedType.value == value,
      onSelected: (val) => controller.selectedType.value = value,
      selectedColor: Colors.amber.shade200,
    );
  }
}
