import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});
  final ProductModel?
  product; // Si es nulo, creamos uno nuevo. Si tiene datos, editamos.
  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<InventoryController>();

  // Controladores para los campos de texto generales
  late TextEditingController _nameCtrl;
  late TextEditingController _stockCtrl;
  late TextEditingController _minimumThresholdCtrl;

  // Controladores para el inventario físico
  final boxesController = TextEditingController(text: '0');
  final sixpacksController = TextEditingController(text: '0');
  final unitsController = TextEditingController(text: '0');

  // Mapa que almacena los controladores de los 6 precios posibles
  // Llaves: unit_clima, unit_fria, sixpack_clima, sixpack_fria, box_clima, box_fria
  final Map<String, TextEditingController> _priceControllers = {};

  @override
  void initState() {
    super.initState();
    // Inicializa los campos generales con datos del producto (si estamos editando) o vacíos
    _nameCtrl = TextEditingController(text: widget.product?.name ?? '');
    _stockCtrl = TextEditingController(
      text: widget.product?.stockUnits.toString() ?? '0',
    );
    _minimumThresholdCtrl = TextEditingController(
      text: widget.product?.minimumThreshold.toString() ?? '72',
    );

    // Inicializa dinámicamente los controladores para la matriz de precios
    _initPriceControllers();

    // Escuchar cambios para actualizar el total automáticamente
    boxesController.addListener(_calculateTotal);
    sixpacksController.addListener(_calculateTotal);
    unitsController.addListener(_calculateTotal);
  }

  /// Crea e inicializa los controladores para cada combinación de presentación y temperatura
  void _initPriceControllers() {
    final types = UnitType.values.map((type) {
      return type.value;
    }).toList();
    final temps = Temperature.values.map((e) => e.value).toList();

    for (var type in types) {
      for (var temp in temps) {
        final key = '${type}_$temp';
        // Si editamos, carga el precio existente; si no, deja el campo vacío
        final initialValue = widget.product?.prices[key]?.toString() ?? '';
        _priceControllers[key] = TextEditingController(text: initialValue);
      }
    }
  }

  void _calculateTotal() {
    int boxes = int.tryParse(boxesController.text) ?? 0;
    int sixpacks = int.tryParse(sixpacksController.text) ?? 0;
    int units = int.tryParse(unitsController.text) ?? 0;

    // Lógica: Caja (24) + Sixpack (6) + Unidades (1)
    _stockCtrl.text = ((boxes * 24) + (sixpacks * 6) + units).toString();
  }

  @override
  void dispose() {
    // Limpieza de memoria: cerramos todos los controladores al destruir la pantalla
    _nameCtrl.dispose();
    _stockCtrl.dispose();
    _minimumThresholdCtrl.dispose();
    for (var ctrl in _priceControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  /// Recolecta los datos del formulario, valida y envía el objeto al controlador
  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      // Extrae los valores de los controladores de precios y los convierte a un Mapa de enteros
      final Map<String, int> pricesMap = {};
      _priceControllers.forEach((key, ctrl) {
        pricesMap[key] = int.tryParse(ctrl.text) ?? 0;
      });

      // Crea la instancia del modelo con la información recolectada
      final newProduct = ProductModel(
        id:
            widget.product?.id ??
            '', // Si es edición, conserva el ID de Firebase
        name: _nameCtrl.text.trim(),
        stockUnits: int.parse(_stockCtrl.text),
        minimumThreshold: int.parse(_minimumThresholdCtrl.text),
        prices: pricesMap,
        imageUrl: widget.product?.imageUrl,
      );

      // Llama al método del controlador para persistir en Firestore
      _controller.saveOrUpdateProduct(newProduct);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productFormPageDetail = ProductFormPageDetail(
      nameCtrl: _nameCtrl,
      stockCtrl: _stockCtrl,
      minimumThresholdCtrl: _minimumThresholdCtrl,
      priceControllers: _priceControllers,
      formKey: _formKey,
      boxesController: boxesController,
      unitsController: unitsController,
      sixpacksController: sixpacksController,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Nueva Cerveza' : 'Editar Producto',
        ),
      ),
      body: context.width >= 600
          ? Center(child: productFormPageDetail)
          : productFormPageDetail,

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 40, right: 16, left: 16),
        child: PrimaryButton(
          label: 'GUARDAR PRODUCTO',
          icon: Icons.save,
          onPressed: _handleSave,
        ),
      ),
    );
  }
}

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
