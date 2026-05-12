import 'package:flutter/foundation.dart' show kIsWeb;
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
  /// Ancho del [PrimaryButton] en [AppBar] (limita el `double.infinity` interno del botón).
  static const double _kAppBarSaveButtonWidth = 240;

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
  late final TextEditingController _unitsPerBoxCtrl;
  late final TextEditingController _costPerBoxCtrl;
  late final TextEditingController _marginAmbientCtrl;
  late final TextEditingController _marginColdCtrl;

  // Mapa que almacena los controladores de los 6 precios posibles
  // Llaves: unit_clima, unit_fria, sixpack_clima, sixpack_fria, box_clima, box_fria
  final Map<String, TextEditingController> _priceControllers = {};

  /// Snapshots del texto de costo por caja y % de margen (clima / fría).
  ///
  /// Si cambia cualquiera de los tres, se vacía la matriz de precios y se repinta (sugerencias/márgenes).
  late String _snapEconomicsCost;
  late String _snapEconomicsAmbient;
  late String _snapEconomicsCold;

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
    _costPerBoxCtrl = TextEditingController(
      text: widget.product != null && widget.product!.costPerBoxCOP > 0
          ? widget.product!.costPerBoxCOP.toString()
          : '',
    );
    final p = widget.product;
    _marginAmbientCtrl = TextEditingController(
      text: p != null && p.targetMarginPercentAmbient > 0
          ? p.targetMarginPercentAmbient.toString()
          : '8',
    );
    _marginColdCtrl = TextEditingController(
      text: p != null && p.targetMarginPercentCold > 0
          ? p.targetMarginPercentCold.toString()
          : '12',
    );
    _unitsPerBoxCtrl = TextEditingController(
      text: '${widget.product?.effectiveUnitsPerBox ?? 24}',
    );

    // Inicializa dinámicamente los controladores para la matriz de precios
    _initPriceControllers();

    if (widget.product != null) {
      final p = widget.product!;
      boxesController.text = p.stockBoxes.toString();
      sixpacksController.text = p.stockSixpacks.toString();
      unitsController.text = p.stockLooseUnits.toString();
    }

    // Escuchar cambios para actualizar el total automáticamente
    boxesController.addListener(_calculateTotal);
    sixpacksController.addListener(_calculateTotal);
    unitsController.addListener(_calculateTotal);
    _unitsPerBoxCtrl.addListener(_calculateTotal);

    _snapEconomicsCost = _costPerBoxCtrl.text;
    _snapEconomicsAmbient = _marginAmbientCtrl.text;
    _snapEconomicsCold = _marginColdCtrl.text;
    _costPerBoxCtrl.addListener(_onEconomicsInputsChanged);
    _marginAmbientCtrl.addListener(_onEconomicsInputsChanged);
    _marginColdCtrl.addListener(_onEconomicsInputsChanged);
  }

  /// Si cambia el texto del costo por caja o de cualquier % de margen bruto, vacía la matriz de precios.
  ///
  /// Usa comparación por **string** (no solo `int` parseado). Listeners + [PriceInputField.onChanged]
  /// en [ProductFormPageDetail] para cubrir IME y distintas plataformas.
  void _onEconomicsInputsChanged() {
    final cost = _costPerBoxCtrl.text;
    final amb = _marginAmbientCtrl.text;
    final cold = _marginColdCtrl.text;
    if (cost == _snapEconomicsCost &&
        amb == _snapEconomicsAmbient &&
        cold == _snapEconomicsCold) {
      return;
    }
    _snapEconomicsCost = cost;
    _snapEconomicsAmbient = amb;
    _snapEconomicsCold = cold;
    for (final c in _priceControllers.values) {
      c.clear();
    }
    if (mounted) setState(() {});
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
    final upb = ProductModel.normalizeStoredUnitsPerBox(
      int.tryParse(_unitsPerBoxCtrl.text.trim()) ?? 24,
    );

    _stockCtrl.text = ((boxes * upb) + (sixpacks * 6) + units).toString();
  }

  @override
  void dispose() {
    // Limpieza de memoria: cerramos todos los controladores al destruir la pantalla
    _nameCtrl.dispose();
    _stockCtrl.dispose();
    _minimumThresholdCtrl.dispose();
    _costPerBoxCtrl.removeListener(_onEconomicsInputsChanged);
    _marginAmbientCtrl.removeListener(_onEconomicsInputsChanged);
    _marginColdCtrl.removeListener(_onEconomicsInputsChanged);
    _costPerBoxCtrl.dispose();
    _marginAmbientCtrl.dispose();
    _marginColdCtrl.dispose();
    boxesController.dispose();
    sixpacksController.dispose();
    unitsController.dispose();
    _unitsPerBoxCtrl.removeListener(_calculateTotal);
    _unitsPerBoxCtrl.dispose();
    for (var ctrl in _priceControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  /// Recolecta los datos del formulario, valida y envía el objeto al controlador
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    // Extrae los valores de los controladores de precios y los convierte a un Mapa de enteros
    final Map<String, int> pricesMap = {};
    _priceControllers.forEach((key, ctrl) {
      pricesMap[key] = extractNumbersOnly(ctrl.text) ?? 0;
    });

    // Crea la instancia del modelo con la información recolectada
    final newProduct = ProductModel(
      id: widget.product?.id ?? '', // Si es edición, conserva el ID de Firebase
      name: _nameCtrl.text.trim(),
      stockUnits: int.parse(_stockCtrl.text),
      minimumThreshold: int.parse(_minimumThresholdCtrl.text),
      unitsPerBox: ProductModel.normalizeStoredUnitsPerBox(
        int.tryParse(_unitsPerBoxCtrl.text.trim()) ?? 24,
      ),
      costPerBoxCOP: extractNumbersOnly(_costPerBoxCtrl.text) ?? 0,
      targetMarginPercentAmbient:
          int.tryParse(_marginAmbientCtrl.text.trim()) ?? 0,
      targetMarginPercentCold: int.tryParse(_marginColdCtrl.text.trim()) ?? 0,
      prices: pricesMap,
      imageUrl: widget.product?.imageUrl,
    );

    await _controller.saveOrUpdateProduct(newProduct);
  }

  /// En [AppBar], envolver en [SizedBox] con [_kAppBarSaveButtonWidth] para acotar el ancho del botón.
  Widget _savePrimaryButton() {
    return Obx(
      () => PrimaryButton(
        label: 'GUARDAR PRODUCTO',
        icon: Icons.save,
        isLoading: _controller.isSavingProduct.value,
        onPressed: _controller.isSavingProduct.value ? null : _handleSave,
      ),
    );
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
      unitsPerBoxController: _unitsPerBoxCtrl,
      costPerBoxController: _costPerBoxCtrl,
      marginAmbientPercentController: _marginAmbientCtrl,
      marginColdPercentController: _marginColdCtrl,
      onEconomicsFieldsChanged: _onEconomicsInputsChanged,
    );

    final w = LayoutService.screenW(context);
    final wide = w >= LayoutService.wideLayoutBreakpoint;
    // Web o vista ancha: sin bottomNavigationBar (padding móvil); el guardado va en body o AppBar.
    final embedSaveInBody = kIsWeb || wide;
    // Web en ventana ancha: guardar en AppBar (estilo escritorio), sin duplicar al pie.
    final saveInAppBar = kIsWeb && wide;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product == null ? 'Nueva Cerveza' : 'Editar Producto',
        ),
        actions: [
          if (saveInAppBar)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: SizedBox(
                width: _kAppBarSaveButtonWidth,
                child: _savePrimaryButton(),
              ),
            ),
        ],
      ),
      body: embedSaveInBody
          ? (saveInAppBar
                ? Center(child: productFormPageDetail)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: wide
                            ? Center(child: productFormPageDetail)
                            : productFormPageDetail,
                      ),
                      SafeArea(
                        top: false,
                        minimum: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: _savePrimaryButton(),
                        ),
                      ),
                    ],
                  ))
          : productFormPageDetail,
      bottomNavigationBar: embedSaveInBody
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 50, right: 16, left: 16),
              child: _savePrimaryButton(),
            ),
    );
  }
}
