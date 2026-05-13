import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';

class ProductFormPageDetail extends StatelessWidget {
  final ProductModel?
  product; // Si es nulo, creamos uno nuevo. Si tiene datos, editamos.
  // Controladores para los campos de texto generales
  final TextEditingController nameCtrl;
  final TextEditingController stockCtrl;
  final TextEditingController minimumThresholdCtrl;
  // Controladores para el inventario físico
  final TextEditingController boxesController;
  final TextEditingController sixpacksController;
  final TextEditingController unitsController;
  final TextEditingController unitsPerBoxController;
  final TextEditingController costPerBoxController;
  final TextEditingController marginAmbientPercentController;
  final TextEditingController marginColdPercentController;

  /// Tras editar costo por caja o % de margen (clima/fría); la página vacía la matriz de precios si cambió la economía.
  final VoidCallback? onEconomicsFieldsChanged;
  final GlobalKey<FormState> formKey;

  // Mapa que almacena los controladores de los 6 precios posibles
  // Llaves: unit_clima, unit_fria, sixpack_clima, sixpack_fria, box_clima, box_fria
  final Map<String, TextEditingController> priceControllers;

  const ProductFormPageDetail({
    super.key,
    this.product,
    required this.nameCtrl,
    required this.stockCtrl,
    required this.minimumThresholdCtrl,
    required this.priceControllers,
    required this.formKey,
    required this.boxesController,
    required this.sixpacksController,
    required this.unitsController,
    required this.unitsPerBoxController,
    required this.costPerBoxController,
    required this.marginAmbientPercentController,
    required this.marginColdPercentController,
    this.onEconomicsFieldsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      // Limita el ancho en Web para que el formulario sea legible y no gigante
      constraints: const BoxConstraints(maxWidth: 700),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Información General'),
              CustomTextField(
                controller: nameCtrl,
                label: 'Nombre del Producto (Cerveza, Gaseosa...)',
                icon: Icons.sports_bar_outlined,
              ),
              const SizedBox(height: 8),
              _buildSectionTitle('Inventario físico'),
              CustomTextField(
                controller: unitsPerBoxController,
                label: 'Unidades por caja (1–999; típ. 24, 12 o 30)',
                icon: Icons.view_module_outlined,
                isNumber: true,
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 1 || n > 999) {
                    return 'Indica un número entre 1 y 999';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              BuildStockBreakdownTable(
                unitsController: unitsController,
                sixpacksController: sixpacksController,
                boxesController: boxesController,
                unitsPerBoxController: unitsPerBoxController,
              ),
              const SizedBox(height: 15),
              Row(
                spacing: 15,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: stockCtrl,
                      label: 'Stock',
                      icon: Icons.inventory,
                      isNumber: true,
                    ),
                  ),
                  Expanded(
                    child: CustomTextField(
                      controller: minimumThresholdCtrl,
                      label: 'Mínimo',
                      icon: Icons.warning,
                      isNumber: true,
                    ),
                  ),
                ],
              ),
              _buildSectionTitle('Costo por caja (COP)'),
              PriceInputField(
                controller: costPerBoxController,
                labelText:
                    'Costo de una caja (según unidades por caja arriba)',
                prefixIcon: Icons.payments_outlined,
                validator: (_) => null,
                onChanged: (_) => onEconomicsFieldsChanged?.call(),
              ),

              // const SizedBox(height: 12),
              // Text(
              //   'Margen bruto objetivo como % del precio de venta por temperatura '
              //   '(precio sugerido = costo ÷ (1 − %/100)). Se usa en la matriz.',
              //   style: TextStyle(fontSize: 13, color: Colors.blueGrey.shade700),
              // ),
              _buildSectionTitle(
                'Margen bruto como % del precio de venta (clima y fría)',
              ),

              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: marginAmbientPercentController,
                      label: '% margen Caliente',
                      isNumber: true,
                      suffixText: '%',
                      onChanged: (_) => onEconomicsFieldsChanged?.call(),
                    ),
                  ),
                  Expanded(
                    child: CustomTextField(
                      controller: marginColdPercentController,
                      label: '% margen fría',
                      isNumber: true,
                      suffixText: '%',
                      onChanged: (_) => onEconomicsFieldsChanged?.call(),
                    ),
                  ),
                ],
              ),
              _buildSectionTitle('Matriz de Precios (COP)'),
              BuildPriceMatrix(
                priceControllers: priceControllers,
                costPerBoxController: costPerBoxController,
                marginAmbientController: marginAmbientPercentController,
                marginColdController: marginColdPercentController,
                unitsPerBoxController: unitsPerBoxController,
              ),
              _buildSectionTitle('Margen bruto por venta (COP)'),
              BuildMarginMatrix(
                costPerBoxController: costPerBoxController,
                priceControllers: priceControllers,
                unitsPerBoxController: unitsPerBoxController,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Crea un título estilizado para separar las secciones del formulario
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey,
        ),
      ),
    );
  }
}
