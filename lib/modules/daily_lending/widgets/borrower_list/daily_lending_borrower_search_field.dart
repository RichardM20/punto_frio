import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/daily_lending/controllers/daily_lending_controller.dart';

/// Campo de búsqueda de deudores (mobile y web).
class DailyLendingBorrowerSearchField extends GetView<DailyLendingController> {
  const DailyLendingBorrowerSearchField({
    super.key,
    required this.labelText,
    this.hintText,
  });

  final String labelText;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final hasQuery = controller.isSearching;
      return CustomTextField(
        controller: controller.searchController,
        labelText: labelText,
        hintText: hintText ?? labelText,
        icon: Icons.search,
        validator: (_) => null,
        onChanged: controller.updateSearch,
        suffixIcon: hasQuery
            ? IconButton(
                tooltip: 'Limpiar búsqueda',
                icon: const Icon(Icons.close),
                onPressed: controller.clearSearch,
              )
            : null,
      );
    });
  }
}
