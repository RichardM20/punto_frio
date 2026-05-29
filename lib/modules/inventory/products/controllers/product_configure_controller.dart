import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/widgets/add_presentation/presentation_template_catalog.dart';

/// Estado reactivo (GetX) del formulario **Configurar producto** (Fase 1).
///
/// Centraliza datos básicos, costo normalizado a unidad base, toggles de variación
/// (frío / clima), presentaciones de venta y cantidades de stock inicial.
/// Persistencia: [saveProduct] → [ProductRepository.saveProduct] (Firestore).
/// Reglas de reinicio del borrador: `docs/modulo_productos/MODULE_SPEC.md`.
class ProductConfigureController extends GetxController {
  ProductConfigureController({
    required ProductRepository productRepository,
    this.productId,
    ProductModel? initialProduct,
  }) : _productRepository = productRepository,
       _initialProduct = initialProduct;

  final ProductRepository _productRepository;
  final String? productId;
  final ProductModel? _initialProduct;

  /// Id del documento en edición; `null` en alta.
  final RxnString editingProductId = RxnString();

  /// Stock total persistido cuando las filas de calculadora no tienen cantidades.
  int _stockUnitsFallback = 0;

  /// `true` mientras se carga el producto para edición.
  final RxBool isLoadingProduct = false.obs;

  /// Acceso al controlador ya inyectado en la ruta actual.
  static ProductConfigureController get to => Get.find();

  // —— Controllers y focus (Flutter) ——

  /// Nombre del producto (obligatorio al guardar).
  final TextEditingController nameController = TextEditingController();

  /// Descripción opcional.
  final TextEditingController descriptionController = TextEditingController();

  /// Etiqueta libre cuando [categoryId] es «otros» (mín. 2 caracteres al guardar).
  final TextEditingController categoryOtherController = TextEditingController();

  /// Costo COP en la presentación de referencia ([costReferenceTemplateId]).
  final TextEditingController costInputController = TextEditingController();

  /// Unidades por caja cuando el costo se refiere a plantilla «caja»; texto sincronizado con [unitsPerBox].
  final TextEditingController unitsPerBoxController = TextEditingController(
    text: '$kDefaultUnitsPerBox',
  );

  /// Al perder foco dispara [onCostInputEditingComplete] si el valor COP cambió.
  final FocusNode costInputFocusNode = FocusNode();

  /// Al perder foco normaliza [unitsPerBox] desde el texto del campo.
  final FocusNode unitsPerBoxFocusNode = FocusNode();

  /// Umbral mínimo de inventario en [baseUnitType] (mapea a `ProductModel.minimumThreshold`).
  final TextEditingController minimumStockController = TextEditingController();

  // —— Estado reactivo (Rx) ——

  /// Id de categoría del catálogo (`product_category_catalog`); default «otros».
  final RxString categoryId = kCategoryIdOtros.obs;

  /// Unidad base de inventario: `unidad`, `gramos`, `mililitros`, etc.
  final RxString baseUnitType = kBaseUnitUnidad.obs;

  /// Plantilla sobre la que se ingresa el costo (`unidad`, `sixpack`, `caja`, …).
  final RxString costReferenceTemplateId = 'unidad'.obs;

  /// Factor divisor cuando la referencia de costo es «caja»; default [kDefaultUnitsPerBox].
  final RxInt unitsPerBox = kDefaultUnitsPerBox.obs;

  /// Si el producto se vende en versión fría (afecta [pricingUiMode]).
  final RxBool sellCold = false.obs;

  /// Si el producto se vende a temperatura ambiente / clima (afecta [pricingUiMode]).
  final RxBool sellAmbient = false.obs;

  /// Presentaciones de venta agregadas o editadas desde el sheet; incluye [SalePresentationModel.stockQuantity].
  final RxList<SalePresentationModel> presentations =
      <SalePresentationModel>[].obs;

  /// `true` mientras [saveProduct] está en curso.
  final RxBool isSaving = false.obs;

  /// Último costo COP confirmado al salir del campo; evita reinicios si el foco cambia sin editar.
  int _committedCostInputCop = 0;

  // —— Derivados de UI y pricing ——

  /// Modo de precios según [sellCold] y [sellAmbient] (`single`, `coldOnly`, `ambientOnly`, `dual`).
  ProductPricingUiMode get pricingUiMode => productPricingUiMode(
    sellCold: sellCold.value,
    sellAmbient: sellAmbient.value,
  );

  /// Muestra campos / columnas de precio frío en listas, sheet y ganancias.
  bool get showPrecioFrio =>
      pricingUiMode == ProductPricingUiMode.coldOnly ||
      pricingUiMode == ProductPricingUiMode.dual;

  /// Muestra campos / columnas de precio clima en listas, sheet y ganancias.
  bool get showPrecioClima =>
      pricingUiMode == ProductPricingUiMode.ambientOnly ||
      pricingUiMode == ProductPricingUiMode.dual;

  /// Modo precio único (ambos toggles apagados).
  bool get showPrecioUnico => pricingUiMode == ProductPricingUiMode.single;

  /// Plantillas de presentación disponibles para [baseUnitType] y [unitsPerBox].
  List<PresentationTemplate> get presentationCatalog =>
      presentationTemplatesForBaseUnit(
        baseUnitType.value,
        unitsPerBox: unitsPerBox.value,
      );

  /// Campo «unidades en la caja» solo si el costo referido es plantilla `caja`.
  bool get showUnitsPerBoxField =>
      costReferenceTemplateId.value == kPresentationTemplateCaja;

  /// Factor para normalizar costo ingresado → costo por unidad base (caja usa [unitsPerBox]).
  int get costReferenceConversionFactor {
    if (costReferenceTemplateId.value == kPresentationTemplateCaja) {
      return unitsPerBox.value;
    }
    final t = templateById(presentationCatalog, costReferenceTemplateId.value);
    return t?.conversionFactor ?? 1;
  }

  /// Costo ingresado parseado desde [costInputController] (solo dígitos, COP).
  int get costInputCop => extractNumbersOnly(costInputController.text) ?? 0;

  /// `costo_ingresado ÷ factor_referencia`; base para costos por presentación y márgenes.
  num get costPerBaseUnitCop => costPerBaseUnitFromPresentationCost(
    costPresentationCop: costInputCop,
    referenceConversionFactor: costReferenceConversionFactor,
  );

  /// Etiqueta del campo costo según plantilla de referencia (p. ej. «COSTO POR CAJA (COP)»).
  String get costInputLabel {
    final t = templateById(presentationCatalog, costReferenceTemplateId.value);
    if (t == null) return 'COSTO (COP)';
    return costInputLabelForTemplate(t.label);
  }

  /// Hint bajo el costo con equivalencia por unidad/gramo/mililitro base; `null` si costo ≤ 0.
  String? get costPerBaseEquivalentHint {
    if (costPerBaseUnitCop <= 0) return null;
    final unitLabel = switch (baseUnitType.value) {
      kBaseUnitGramos => 'gramo',
      kBaseUnitMililitros => 'mililitro',
      _ => 'unidad',
    };
    return '≈ ${costPerBaseUnitCop.toCOPCost} por $unitLabel (base inventario)';
  }

  /// Suma de cantidades en calculadora; si todas son 0, usa stock persistido en edición.
  int get computedStockUnits {
    final fromRows = totalStockUnitsFromPresentations(presentations);
    if (fromRows > 0) return fromRows;
    return _stockUnitsFallback;
  }

  /// Título de la sección de presentaciones según unidad base (p. ej. «Presentaciones de venta»).
  String get presentationsSectionTitleValue =>
      presentationsSectionTitle(baseUnitType.value);

  /// Etiqueta del total de stock (p. ej. «unidades base»).
  String get stockTotalLabel => stockTotalBaseLabel(baseUnitType.value);

  /// Etiqueta del input stock mínimo según [baseUnitType].
  String get minimumStockInputLabelValue =>
      minimumStockInputLabel(baseUnitType.value);

  /// Subtítulo del campo stock mínimo en calculadora de stock.
  String get minimumStockSubtitleValue =>
      minimumStockFieldSubtitle(baseUnitType.value);

  /// Valor entero en unidad base; `0` si el campo está vacío o inválido.
  int get minimumStockBaseUnits =>
      int.tryParse(minimumStockController.text.trim()) ?? 0;

  /// Sufijo de conversión en filas de lista (p. ej. «und», «g», «ml»).
  String get conversionSuffix =>
      conversionSuffixForBaseUnit(baseUnitType.value);

  /// `true` cuando [categoryId] es la categoría «otros» y se exige [categoryOtherController].
  bool get isCategoryOtros => categoryId.value == kCategoryIdOtros;

  /// Edición de producto configurable ya guardado en Firestore.
  bool get isEditing {
    final id = editingProductId.value;
    return id != null && id.isNotEmpty;
  }

  @override
  void onInit() {
    super.onInit();
    costInputFocusNode.addListener(_onCostInputFocusChanged);
    unitsPerBoxFocusNode.addListener(_onUnitsPerBoxFocusChanged);
    _bootstrapProduct();
  }

  Future<void> _bootstrapProduct() async {
    final preset = _initialProduct;
    if (preset != null) {
      loadFromProduct(preset);
      return;
    }
    final id = productId?.trim();
    if (id == null || id.isEmpty) {
      _resetDraftForCreate();
      return;
    }
    isLoadingProduct.value = true;
    try {
      final loaded = await _productRepository.fetchProductById(id);
      if (loaded == null) {
        CustomSnackbar.showError(
          title: 'Producto',
          message: 'No se encontró el producto.',
        );
        if (Get.isRegistered<ProductConfigureController>()) {
          Get.back();
        }
        return;
      }
      loadFromProduct(loaded);
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      Get.back();
    } finally {
      isLoadingProduct.value = false;
    }
  }

  /// Borrador vacío para alta (sin [productId]).
  void _resetDraftForCreate() {
    editingProductId.value = null;
    _stockUnitsFallback = 0;
    isLoadingProduct.value = false;
    nameController.clear();
    descriptionController.clear();
    categoryOtherController.clear();
    categoryId.value = kCategoryIdOtros;
    baseUnitType.value = kBaseUnitUnidad;
    sellCold.value = false;
    sellAmbient.value = false;
    unitsPerBox.value = kDefaultUnitsPerBox;
    unitsPerBoxController.text = '$kDefaultUnitsPerBox';
    minimumStockController.clear();
    _resetCostContext();
    presentations.clear();
  }

  /// Rellena el borrador desde [product] sin disparar reinicios de toggles/costo.
  void loadFromProduct(ProductModel product) {
    editingProductId.value = product.id;
    _stockUnitsFallback = product.stockUnits;
    nameController.text = product.name;
    descriptionController.text = product.description;
    categoryId.value = product.categoryId;
    if (product.categoryId == kCategoryIdOtros) {
      categoryOtherController.text = product.categoryOtherLabel ?? '';
    } else {
      categoryOtherController.clear();
    }
    baseUnitType.value = product.baseUnitType;
    sellCold.value = product.sellCold;
    sellAmbient.value = product.sellAmbient;
    unitsPerBox.value = product.effectiveUnitsPerBox;
    unitsPerBoxController.text = '${product.effectiveUnitsPerBox}';
    minimumStockController.text = '${product.minimumThreshold}';

    final ref = ConfigurableProductMapper.inferCostReference(product: product);
    costReferenceTemplateId.value = normalizeCostReferenceTemplateId(
      baseUnitType: product.baseUnitType,
      templateId: ref.templateId,
      unitsPerBox: product.effectiveUnitsPerBox,
    );
    final inputCop = ref.inputCop;
    costInputController.text = inputCop > 0 ? '$inputCop' : '';
    _committedCostInputCop = inputCop;

    presentations.assignAll(
      hydratePresentationStockFromTotal(
        presentations: product.salePresentations,
        totalStockUnits: product.stockUnits,
      ),
    );
    presentations.refresh();
  }

  /// Delega a [onCostInputEditingComplete] cuando el campo de costo pierde el foco.
  void _onCostInputFocusChanged() {
    if (!costInputFocusNode.hasFocus) {
      onCostInputEditingComplete();
    }
  }

  /// Delega a [onUnitsPerBoxEditingComplete] cuando el campo de unidades por caja pierde el foco.
  void _onUnitsPerBoxFocusChanged() {
    if (!unitsPerBoxFocusNode.hasFocus) {
      onUnitsPerBoxEditingComplete();
    }
  }

  /// Actualiza [categoryId]; limpia [categoryOtherController] si deja de ser «otros».
  void setCategoryId(String? id) {
    if (id == null) return;
    categoryId.value = id;
    if (id != kCategoryIdOtros) {
      categoryOtherController.clear();
    }
  }

  /// Cambia [baseUnitType] y reinicia costo, variación (toggles), presentaciones y stock.
  void setBaseUnitType(String? id) {
    if (id == null || id == baseUnitType.value) return;
    baseUnitType.value = id;
    _resetCostContext();
    _resetVariationsPresentationsAndStock();
  }

  /// Cambia la plantilla de referencia del costo; si es «caja», restaura [unitsPerBox] por defecto.
  void setCostReferenceTemplateId(String? id) {
    if (id == null || id == costReferenceTemplateId.value) return;
    costReferenceTemplateId.value = id;
    if (id == kPresentationTemplateCaja) {
      unitsPerBox.value = kDefaultUnitsPerBox;
      unitsPerBoxController.text = '$kDefaultUnitsPerBox';
    }
    _resetVariationsPresentationsAndStock();
  }

  /// Asigna [unitsPerBox] (mínimo 1) y sincroniza el [TextEditingController]; vacía presentaciones si cambia.
  void setUnitsPerBox(int value) {
    final n = value < 1 ? kDefaultUnitsPerBox : value;
    if (n == unitsPerBox.value) return;
    unitsPerBox.value = n;
    if (unitsPerBoxController.text != '$n') {
      unitsPerBoxController.text = '$n';
    }
    _resetVariationsPresentationsAndStock();
  }

  /// Lee el texto de [unitsPerBoxController] al confirmar edición y llama [setUnitsPerBox].
  void onUnitsPerBoxEditingComplete() {
    final v = int.tryParse(unitsPerBoxController.text.trim());
    if (v == null || v < 1) return;
    setUnitsPerBox(v);
  }

  /// Al confirmar el costo: recalcula precios no manuales o reinicia si aún no hay presentaciones.
  void onCostInputEditingComplete() {
    final cop = costInputCop;
    if (cop == _committedCostInputCop) return;
    _committedCostInputCop = cop;
    if (presentations.isEmpty) {
      _resetVariationsPresentationsAndStock();
      return;
    }
    final refreshed = refreshPresentationsPricesAfterCostChange(
      items: presentations.toList(),
      mode: pricingUiMode,
      costPerBaseUnitCop: costPerBaseUnitCop,
    );
    presentations.assignAll(refreshed);
    presentations.refresh();
  }

  /// Restablece referencia de costo, campo de costo, unidades por caja y [_committedCostInputCop].
  void _resetCostContext() {
    final catalog = presentationTemplatesForBaseUnit(
      baseUnitType.value,
      unitsPerBox: unitsPerBox.value,
    );
    costReferenceTemplateId.value = normalizeCostReferenceTemplateId(
      baseUnitType: baseUnitType.value,
      templateId: catalog.isNotEmpty ? catalog.first.id : null,
      unitsPerBox: unitsPerBox.value,
    );
    costInputController.clear();
    _committedCostInputCop = 0;
    unitsPerBox.value = kDefaultUnitsPerBox;
    unitsPerBoxController.text = '$kDefaultUnitsPerBox';
  }

  /// Apaga toggles frío/clima y vacía presentaciones y cantidades de stock.
  void _resetVariationsPresentationsAndStock() {
    sellCold.value = false;
    sellAmbient.value = false;
    _resetPresentationsAndStock();
  }

  /// Vacía [presentations], cantidades y stock mínimo (los toggles de variación no se modifican aquí).
  void _resetPresentationsAndStock() {
    presentations.clear();
    minimumStockController.clear();
  }

  /// Activa o desactiva venta fría; al cambiar el modo de precio reinicia presentaciones y stock.
  void setSellCold(bool value) {
    if (value == sellCold.value) return;
    sellCold.value = value;
    _onPricingTogglesChanged();
  }

  /// Activa o desactiva venta clima; al cambiar el modo de precio reinicia presentaciones y stock.
  void setSellAmbient(bool value) {
    if (value == sellAmbient.value) return;
    sellAmbient.value = value;
    _onPricingTogglesChanged();
  }

  /// Tras cambiar [pricingUiMode], los precios capturados ya no aplican → lista y stock en cero.
  void _onPricingTogglesChanged() {
    _resetPresentationsAndStock();
  }

  /// Convierte un borrador del sheet en [SalePresentationModel] y lo agrega a [presentations].
  void addPresentationFromDraft(SalePresentationDraft draft) {
    presentations.add(
      salePresentationFromDraft(draft: draft, mode: pricingUiMode),
    );
  }

  /// Sustituye la presentación en [index] manteniendo `id` y [SalePresentationModel.stockQuantity].
  void updatePresentationFromDraft(int index, SalePresentationDraft draft) {
    if (index < 0 || index >= presentations.length) return;
    final previous = presentations[index];
    presentations[index] = salePresentationFromDraft(
      draft: draft,
      mode: pricingUiMode,
      id: previous.id,
      stockQuantity: previous.stockQuantity,
    );
  }

  /// Elimina la presentación en [index] si el índice es válido.
  void removePresentationAt(int index) {
    if (index < 0 || index >= presentations.length) return;
    presentations.removeAt(index);
  }

  /// Actualiza la cantidad de stock inicial de la presentación identificada por [presentationId].
  void setPresentationStockQuantity(String presentationId, int qty) {
    final i = presentations.indexWhere((p) => p.id == presentationId);
    if (i < 0) return;
    final p = presentations[i];
    presentations[i] = p.copyWith(stockQuantity: qty < 0 ? 0 : qty);
    presentations.refresh();
  }

  /// Cantidad en unidades de presentación (no base) para [presentationId]; 0 si no existe.
  int stockQuantityFor(String presentationId) {
    final p = presentations.firstWhereOrNull((e) => e.id == presentationId);
    return p?.stockQuantity ?? 0;
  }

  /// Validación Fase 1 antes de persistir. Retorna mensaje de error o `null` si el borrador es válido.
  ///
  /// Comprueba: nombre, categoría «otros», ≥1 presentación, costo y precios según [pricingUiMode].
  /// Ver también `MODULE_SPEC.md` § Validación al guardar.
  String? validateForSave() {
    if (nameController.text.trim().isEmpty) {
      return 'Ingrese el nombre del producto';
    }
    final otherLen = categoryOtherController.text.trim().length;
    if (isCategoryOtros && otherLen < 2) {
      return 'Especifique la categoría (mínimo 2 caracteres)';
    }
    if (isCategoryOtros && otherLen > 60) {
      return 'La categoría «otros» admite máximo 60 caracteres';
    }
    if (presentations.isEmpty) {
      return 'Agregue al menos una presentación de venta';
    }
    if (costInputCop <= 0) {
      return 'Ingrese el costo del producto';
    }
    if (costPerBaseUnitCop <= 0) {
      return 'Revise el costo y la presentación de referencia';
    }
    if (showUnitsPerBoxField && unitsPerBox.value < 1) {
      return 'Indique cuántas unidades trae la caja';
    }
    for (final p in presentations) {
      final err = _validatePresentationPrices(p);
      if (err != null) return err;
    }
    if (minimumStockBaseUnits <= 0) {
      return 'Indique el stock mínimo en ${stockTotalLabel.toLowerCase()} base';
    }
    final barcodeErr = _validatePresentationBarcodesUnique();
    if (barcodeErr != null) return barcodeErr;
    return null;
  }

  /// Rechaza códigos duplicados entre presentaciones del borrador y del catálogo.
  String? _validatePresentationBarcodesUnique() {
    final seenInDraft = <String>{};
    for (final p in presentations) {
      final code = p.barcode?.trim() ?? '';
      if (code.isEmpty) continue;
      final key = code.toLowerCase();
      if (seenInDraft.contains(key)) {
        return 'El código «$code» está repetido en dos presentaciones de este producto';
      }
      seenInDraft.add(key);
    }

    if (!Get.isRegistered<InventoryController>()) return null;
    final selfId = editingProductId.value?.trim() ?? '';
    for (final code in seenInDraft) {
      for (final product in InventoryController.to.products) {
        if (product.id == selfId) continue;
        for (final pres in product.salePresentations) {
          final other = pres.barcode?.trim() ?? '';
          if (other.isNotEmpty && other.toLowerCase() == code) {
            return 'El código ya está en «${product.name} — ${pres.name}»';
          }
        }
      }
    }
    return null;
  }

  /// Valida precios de una presentación según [pricingUiMode] activo.
  String? _validatePresentationPrices(SalePresentationModel p) {
    switch (pricingUiMode) {
      case ProductPricingUiMode.single:
        if (p.priceSingleCop <= 0) {
          return 'Defina precio de venta en «${p.name}»';
        }
      case ProductPricingUiMode.coldOnly:
        if (p.priceColdCop <= 0) {
          return 'Defina precio fría en «${p.name}»';
        }
      case ProductPricingUiMode.ambientOnly:
        if (p.priceAmbientCop <= 0) {
          return 'Defina precio clima en «${p.name}»';
        }
      case ProductPricingUiMode.dual:
        if (p.priceColdCop <= 0 || p.priceAmbientCop <= 0) {
          return 'Defina precios fría y clima en «${p.name}»';
        }
    }
    return null;
  }

  /// Valida el borrador, persiste en Firestore y cierra la pantalla.
  Future<void> saveProduct() async {
    if (!AuthorizationService.instance.capabilities.canCreateProducts) {
      CustomSnackbar.showFailure(
        const PermissionFailure('Solo el dueño puede guardar productos.'),
      );
      return;
    }
    final error = validateForSave();
    if (error != null) {
      CustomSnackbar.showError(title: 'Producto', message: error);
      return;
    }
    isSaving.value = true;
    try {
      final product = ConfigurableProductMapper.fromConfigureDraft(
        productId: editingProductId.value,
        name: nameController.text,
        description: descriptionController.text,
        categoryId: categoryId.value,
        categoryOtherLabel: isCategoryOtros
            ? categoryOtherController.text
            : null,
        baseUnitType: baseUnitType.value,
        sellCold: sellCold.value,
        sellAmbient: sellAmbient.value,
        pricingUiMode: pricingUiMode,
        costPerBaseUnitCop: costPerBaseUnitCop,
        costReferenceTemplateId: costReferenceTemplateId.value,
        costReferenceInputCop: costInputCop,
        unitsPerBox: unitsPerBox.value,
        presentations: presentations.toList(),
        stockUnits: computedStockUnits,
        minimumThreshold: minimumStockBaseUnits,
      );
      await _productRepository.saveProduct(product);
      if (Get.isRegistered<ProductConfigureController>()) {
        Get.back();
      }
      SchedulerBinding.instance.addPostFrameCallback((_) {
        CustomSnackbar.showSuccess(
          title: isEditing ? 'Producto actualizado' : 'Producto guardado',
          message:
              '«${product.name}»: ${presentations.length} presentación(es), '
              '$computedStockUnits ${stockTotalLabel.toLowerCase()} base.',
        );
      });
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    costInputFocusNode.removeListener(_onCostInputFocusChanged);
    unitsPerBoxFocusNode.removeListener(_onUnitsPerBoxFocusChanged);
    costInputFocusNode.dispose();
    unitsPerBoxFocusNode.dispose();
    nameController.dispose();
    descriptionController.dispose();
    categoryOtherController.dispose();
    costInputController.dispose();
    unitsPerBoxController.dispose();
    minimumStockController.dispose();
    super.onClose();
  }
}
