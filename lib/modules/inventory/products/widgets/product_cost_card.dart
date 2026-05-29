import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/controllers/product_configure_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/widgets/add_presentation/presentation_template_catalog.dart';

/// Sección **Costos del producto**: plantilla de referencia y monto COP de adquisición.
class ProductCostCard extends GetView<ProductConfigureController> {
  const ProductCostCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: AppDesignColors.surface,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 12,
            children: [
              Expanded(
                child: Obx(
                  () => CustomDropdownHideUnderline<String>(
                    labelText: 'COSTO REFERIDO A',
                    initialValue: normalizeCostReferenceTemplateId(
                      baseUnitType: c.baseUnitType.value,
                      templateId: c.costReferenceTemplateId.value,
                      unitsPerBox: c.unitsPerBox.value,
                    ),
                    items: c.presentationCatalog
                        .map(
                          (t) => DropdownMenuItem<String>(
                            value: t.id,
                            child: Text(t.label),
                          ),
                        )
                        .toList(),
                    onChanged: c.setCostReferenceTemplateId,
                  ),
                ),
              ),
              Expanded(
                child: Obx(
                  () => PriceInputField(
                    controller: c.costInputController,
                    focusNode: c.costInputFocusNode,
                    labelText: c.costInputLabel,
                    hintText: 'Ej: 36984',
                    showCurrencyPrefix: false,
                    validator: (_) => null,
                    onEditingComplete: c.onCostInputEditingComplete,
                  ),
                ),
              ),
            ],
          ),
          Obx(() {
            if (!c.showUnitsPerBoxField) return const SizedBox.shrink();
            return CustomTextField(
              controller: c.unitsPerBoxController,
              focusNode: c.unitsPerBoxFocusNode,
              labelText: 'UNIDADES EN LA CAJA (COSTO)',
              hintText: 'Ej: 24',
              isNumber: true,
              onEditingComplete: c.onUnitsPerBoxEditingComplete,
              validator: (_) => null,
            );
          }),
          Obx(() {
            final hint = c.costPerBaseEquivalentHint;
            if (hint == null) return const SizedBox.shrink();
            return Text(
              hint,
              style: AppDesignTextStyles.regularInter12(),
            );
          }),
        ],
      ),
    );
  }
}
