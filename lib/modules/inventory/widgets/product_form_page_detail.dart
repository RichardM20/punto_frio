import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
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
              const SizedBox(height: 15),
              // Fila de inputs de stock
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 5,
                children: [
                  Expanded(
                    child: CustomTextField(
                      icon: Icons.add_box_outlined,
                      label: 'Cajas',
                      controller: boxesController,
                    ),
                  ),
                  Expanded(
                    child: CustomTextField(
                      icon: Icons.sixty_fps_select_outlined,
                      label: 'Sixpacks',
                      controller: sixpacksController,
                    ),
                  ),
                  Expanded(
                    child: CustomTextField(
                      icon: Icons.ad_units_outlined,
                      label: 'Unidades',
                      controller: unitsController,
                    ),
                  ),
                ],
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
              const SizedBox(height: 30),
              _buildSectionTitle('Matriz de Precios (COP)'),
              BuildPriceMatrix(
                priceControllers: priceControllers,
              ), // Genera la tabla de precios adaptable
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
