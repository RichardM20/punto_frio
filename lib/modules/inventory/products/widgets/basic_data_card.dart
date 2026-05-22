import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/controllers/product_configure_controller.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/widgets/add_presentation/presentation_template_catalog.dart';

/// Sección **Datos básicos**: nombre, categoría, unidad base, costo y unidades por caja.
///
/// Enlaza [ProductConfigureController]; reinicios de presentaciones vía controller al cambiar costo/unidad.
class BasicDataCard extends GetView<ProductConfigureController> {
  const BasicDataCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white,
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 0),
          CustomTextField(
            controller: c.nameController,
            labelText: 'NOMBRE DEL PRODUCTO',
            hintText: 'Ej: Cerveza Club Colombia',
            validator: (_) => null,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 12,
            children: [
              Expanded(
                child: Obx(
                  () => CustomDropdownHideUnderline<String>(
                    labelText: 'CATEGORÍA',
                    initialValue: c.categoryId.value,
                    items: kProductCategories
                        .map(
                          (cat) => DropdownMenuItem<String>(
                            value: cat.id,
                            child: Text(cat.label),
                          ),
                        )
                        .toList(),
                    onChanged: c.setCategoryId,
                  ),
                ),
              ),
              Expanded(
                child: Obx(
                  () => CustomDropdownHideUnderline<String>(
                    labelText: 'UNIDAD BASE',
                    initialValue: c.baseUnitType.value,
                    items: kBaseUnits
                        .map(
                          (u) => DropdownMenuItem<String>(
                            value: u.id,
                            child: Text(u.label),
                          ),
                        )
                        .toList(),
                    onChanged: c.setBaseUnitType,
                  ),
                ),
              ),
            ],
          ),
          Obx(() {
            if (!c.isCategoryOtros) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                CustomTextField(
                  controller: c.categoryOtherController,
                  labelText: 'ESPECIFIQUE LA CATEGORÍA',
                  hintText: 'Ej: Helados, Repuestos, Farmacia…',
                  validator: (_) => null,
                ),
              ],
            );
          }),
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
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                height: 1.3,
              ),
            );
          }),
          CustomMultilineTextField(
            controller: c.descriptionController,
            labelText: 'DESCRIPCIÓN',
            hintText: 'Ej: Cerveza rubia tipo Lager con 4.7% de alcohol...',
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}
