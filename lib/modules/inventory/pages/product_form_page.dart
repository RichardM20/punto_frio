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
  final _controller = InventoryController.to;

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
