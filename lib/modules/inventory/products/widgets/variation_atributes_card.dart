import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import '../controllers/product_configure_controller.dart'
    show ProductConfigureController;

/// Sección **Atributos de variación**: toggles frío y clima → [ProductConfigureController.pricingUiMode].
class VariationAttributesCard extends GetView<ProductConfigureController> {
  const VariationAttributesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppDesignColors.surface,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 0),
          Obx(
            () => IconTitleSwitchRow(
              leadingIcon: Icons.ac_unit,
              iconColor: AppDesignColors.variationColdIcon,
              iconCircleColor: AppDesignColors.variationColdSurface,
              title: 'Venta de Producto Frío',
              subtitle: 'Habilita precio diferenciado para nevera',
              value: c.sellCold.value,
              onChanged: c.setSellCold,
            ),
          ),
          Obx(
            () => IconTitleSwitchRow(
              leadingIcon: Icons.wb_sunny_outlined,
              iconColor: AppDesignColors.variationAmbientIcon,
              iconCircleColor: AppDesignColors.variationAmbientSurface,
              title: 'Venta al Clima',
              subtitle: 'Habilita precio estándar de estantería',
              value: c.sellAmbient.value,
              onChanged: c.setSellAmbient,
            ),
          ),
        ],
      ),
    );
  }
}
