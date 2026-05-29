import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/controllers/product_configure_controller.dart';

/// Sección **Datos básicos**: nombre, categoría, unidad base y descripción.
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
            spacing: 8,
            children: [
              Expanded(
                child: CustomTextField(
                  controller: c.barcodeController,
                  labelText: 'CÓDIGO DE BARRAS',
                  hintText: 'Opcional — EAN / UPC',
                  validator: (_) => null,
                ),
              ),
              if (!kIsWeb)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: IconButton.filled(
                    tooltip: 'Escanear código',
                    onPressed: () => openBarcodeScannerSheet(
                      onCodeDetected: (code) {
                        c.barcodeController.text = code;
                      },
                    ),
                    icon: const Icon(Icons.qr_code_scanner),
                    style: IconButton.styleFrom(
                      backgroundColor: AppDesignColors.primary,
                      foregroundColor: AppDesignColors.onPrimary,
                    ),
                  ),
                ),
            ],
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
