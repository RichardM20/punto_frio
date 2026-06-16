import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/product.dart';

/// Abre el bottom sheet de alta o edición de presentación de venta.
///
/// [editIndex]: índice en [ProductConfigureController.presentations] para editar.
void openAddPresentationSheet({int? editIndex}) {
  final c = ProductConfigureController.to;
  if (editIndex != null &&
      (editIndex < 0 || editIndex >= c.presentations.length)) {
    return;
  }
  Get.bottomSheet<void>(
    AddPresentationSheet(editIndex: editIndex),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Bottom sheet de alta o edición de una presentación de venta.
///
/// La lógica margen ↔ precio vive en `presentation_sheet_pricing_utils.dart`;
/// este widget solo enlaza controllers y [ProductConfigureController.pricingUiMode].
class AddPresentationSheet extends StatefulWidget {
  const AddPresentationSheet({super.key, this.editIndex});

  /// Índice en [ProductConfigureController.presentations] al editar; `null` = alta.
  final int? editIndex;

  @override
  State<AddPresentationSheet> createState() => _AddPresentationSheetState();
}

class _AddPresentationSheetState extends State<AddPresentationSheet> {
  /// Plantillas de presentación según unidad base y unidades por caja del producto.
  late final List<PresentationTemplate> _catalog;

  /// Sufijo del factor (p. ej. `und`, `g`, `ml`).
  late final String _conversionSuffix;

  /// Estado del formulario padre (costo base, modo precio, lista de presentaciones).
  final controller = ProductConfigureController.to;

  /// `true` cuando [AddPresentationSheet.editIndex] no es null.
  late final bool _isEditing;

  /// Id de plantilla seleccionada en el dropdown.
  String? _selectedTemplateId;

  /// Factor de conversión a unidad base (editable; prefill desde plantilla).
  late final TextEditingController _conversionCtrl;

  /// Margen % objetivo canal frío (default 12).
  late final TextEditingController _marginColdCtrl;

  /// Margen % objetivo canal clima (default 8).
  late final TextEditingController _marginAmbientCtrl;

  /// Margen % precio único (default 0).
  late final TextEditingController _marginSingleCtrl;

  /// Precio venta fría COP (precio dinámico).
  late final TextEditingController _priceColdCtrl;

  /// Precio venta clima COP (precio dinámico).
  late final TextEditingController _priceAmbientCtrl;

  /// Precio venta único COP (precio dinámico).
  late final TextEditingController _priceSingleCtrl;

  late final TextEditingController _barcodeCtrl;

  bool _priceIsManualCold = false;
  bool _priceIsManualAmbient = false;
  bool _priceIsManualSingle = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.editIndex != null;
    _catalog = presentationTemplatesForBaseUnit(
      controller.baseUnitType.value,
      unitsPerBox: controller.unitsPerBox.value,
    );
    _conversionSuffix = conversionSuffixForBaseUnit(
      controller.baseUnitType.value,
    );
    _marginColdCtrl = TextEditingController(text: '12');
    _marginAmbientCtrl = TextEditingController(text: '8');
    _marginSingleCtrl = TextEditingController(text: '35');
    _priceColdCtrl = TextEditingController();
    _priceAmbientCtrl = TextEditingController();
    _priceSingleCtrl = TextEditingController();

    _barcodeCtrl = TextEditingController();

    if (_isEditing) {
      final p = controller.presentations[widget.editIndex!];
      _barcodeCtrl.text = p.barcode ?? '';
      _selectedTemplateId = templateIdForPresentation(
        presentationName: p.name,
        conversionFactor: p.conversionFactor,
        catalog: _catalog,
      );
      _conversionCtrl = TextEditingController(text: '${p.conversionFactor}');
      _priceIsManualCold = p.priceIsManualCold;
      _priceIsManualAmbient = p.priceIsManualAmbient;
      _priceIsManualSingle = p.priceIsManualSingle;
      _writePricingToFields(
        presentationSheetPricingFromPresentation(
          presentation: p,
          mode: controller.pricingUiMode,
          costPresentationCop: presentationCostCop(
            costPerBaseUnitCop: controller.costPerBaseUnitCop,
            conversionFactor: p.conversionFactor,
          ),
        ),
      );
    } else {
      final firstTemplate = _catalog.isNotEmpty ? _catalog.first : null;
      _selectedTemplateId = firstTemplate?.id;
      _conversionCtrl = TextEditingController(
        text: '${firstTemplate?.conversionFactor ?? 1}',
      );
      _refreshSuggestedPricesFromMargins();
    }
  }

  @override
  void dispose() {
    _conversionCtrl.dispose();
    _marginColdCtrl.dispose();
    _marginAmbientCtrl.dispose();
    _marginSingleCtrl.dispose();
    _priceColdCtrl.dispose();
    _priceAmbientCtrl.dispose();
    _priceSingleCtrl.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  /// Factor parseado desde [_conversionCtrl] (mín. 1).
  int get _conversionFactor =>
      conversionFactorFromFieldText(_conversionCtrl.text);

  /// `round(costo_base × factor)` para márgenes y resumen del sheet.
  int get _costPerPresentationCop => presentationCostCop(
    costPerBaseUnitCop: controller.costPerBaseUnitCop,
    conversionFactor: _conversionFactor,
  );

  /// Lee margen % y precio COP de los [TextEditingController] visibles.
  PresentationSheetPricingValues _readPricingFromFields() =>
      PresentationSheetPricingValues(
        marginColdPercent: int.tryParse(_marginColdCtrl.text.trim()) ?? 0,
        marginAmbientPercent: int.tryParse(_marginAmbientCtrl.text.trim()) ?? 0,
        marginSinglePercent: int.tryParse(_marginSingleCtrl.text.trim()) ?? 0,
        priceColdCop: extractNumbersOnly(_priceColdCtrl.text) ?? 0,
        priceAmbientCop: extractNumbersOnly(_priceAmbientCtrl.text) ?? 0,
        priceSingleCop: extractNumbersOnly(_priceSingleCtrl.text) ?? 0,
      );

  /// Sincroniza [PresentationSheetPricingValues] hacia los inputs visibles.
  ///
  /// [updateMargins] / [updatePrices] acotan el flujo activo:
  /// margen → precio (ambos) o precio → margen (solo márgenes).
  void _writePricingToFields(
    PresentationSheetPricingValues v, {
    bool updateMargins = true,
    bool updatePrices = true,
  }) {
    if (controller.showPrecioFrio) {
      if (updateMargins) {
        _marginColdCtrl.text = '${v.marginColdPercent}';
      }
      if (updatePrices) {
        _priceColdCtrl.text = salePriceTextForInput(v.priceColdCop);
      }
    }
    if (controller.showPrecioClima) {
      if (updateMargins) {
        _marginAmbientCtrl.text = '${v.marginAmbientPercent}';
      }
      if (updatePrices) {
        _priceAmbientCtrl.text = salePriceTextForInput(v.priceAmbientCop);
      }
    }
    if (controller.showPrecioUnico) {
      if (updateMargins) {
        _marginSingleCtrl.text = '${v.marginSinglePercent}';
      }
      if (updatePrices) {
        _priceSingleCtrl.text = salePriceTextForInput(v.priceSingleCop);
      }
    }
  }

  /// Cambia plantilla, prellena factor y recalcula precios desde márgenes %.
  void _onTemplateChanged(String? id) {
    setState(() {
      _selectedTemplateId = id;
      final t = templateById(_catalog, id);
      if (t != null) {
        _conversionCtrl.text = '${t.conversionFactor}';
      }
      _refreshSuggestedPricesFromMargins();
    });
  }

  /// Usuario editó MARGEN % → precio sugerido; el canal deja de ser manual.
  void _onMarginPercentChanged() {
    if (controller.showPrecioFrio) _priceIsManualCold = false;
    if (controller.showPrecioClima) _priceIsManualAmbient = false;
    if (controller.showPrecioUnico) _priceIsManualSingle = false;
    _refreshSuggestedPricesFromMargins();
  }

  /// Usuario editó precio COP → recalcula margen % sin tocar el input de precio.
  ///
  /// Sin [setState]: el margen estimado y el resumen escuchan los controllers.
  void _onPriceChanged() {
    if (controller.showPrecioFrio) _priceIsManualCold = true;
    if (controller.showPrecioClima) _priceIsManualAmbient = true;
    if (controller.showPrecioUnico) _priceIsManualSingle = true;
    _writePricingToFields(
      marginPercentsFromSalePrices(
        mode: controller.pricingUiMode,
        costPresentationCop: _costPerPresentationCop,
        input: _readPricingFromFields(),
      ),
      updatePrices: false,
    );
  }

  /// Factor de conversión cambió → recalcula márgenes % desde precios actuales.
  void _onConversionFactorChanged() {
    setState(() {
      _writePricingToFields(
        marginPercentsFromSalePrices(
          mode: controller.pricingUiMode,
          costPresentationCop: _costPerPresentationCop,
          input: _readPricingFromFields(),
        ),
        updatePrices: false,
      );
    });
  }

  /// Aplica precios sugeridos desde los márgenes % actuales y refresca UI.
  void _refreshSuggestedPricesFromMargins() {
    _writePricingToFields(
      suggestedPricesFromMarginPercents(
        mode: controller.pricingUiMode,
        costPresentationCop: _costPerPresentationCop,
        input: _readPricingFromFields(),
      ),
    );
    setState(() {});
  }

  Listenable _priceFieldsListenable() => Listenable.merge([
        _priceColdCtrl,
        _priceAmbientCtrl,
        _priceSingleCtrl,
      ]);

  /// Promedio de ganancia bruta COP entre canales con precio > 0 (barra resumen).
  String get _avgMarginCopLabel {
    final prices = activeSalePricesForSheetMode(
      mode: controller.pricingUiMode,
      values: _readPricingFromFields(),
    );
    final avg = averageGrossMarginCop(
      mode: controller.pricingUiMode,
      priceSingleCop: prices.priceSingleCop,
      priceColdCop: prices.priceColdCop,
      priceAmbientCop: prices.priceAmbientCop,
      costPresentationCop: _costPerPresentationCop,
    );
    if (avg <= 0) return '—';
    return avg.toCOP;
  }

  /// Icono tendencia al alza en [AddPresentationCostSummaryBar].
  bool get _showTrendUp => presentationSheetHasPositiveMarginTrend(
    mode: controller.pricingUiMode,
    costPresentationCop: _costPerPresentationCop,
    values: _readPricingFromFields(),
  );

  /// Valida plantilla, arma [SalePresentationDraft] y llama add/update en el controller.
  void _confirm() {
    final template = templateById(_catalog, _selectedTemplateId);
    if (template == null) {
      CustomSnackbar.showError(
        title: 'Presentación',
        message: 'Seleccione una presentación',
      );
      return;
    }
    final draft = SalePresentationDraft(
      nombre: template.label,
      conversionFactor: _conversionFactor,
      barcode: _barcodeCtrl.text.trim().isEmpty
          ? null
          : _barcodeCtrl.text.trim(),
      precioFrioCop: controller.showPrecioFrio
          ? (extractNumbersOnly(_priceColdCtrl.text) ?? 0)
          : controller.showPrecioUnico
          ? (extractNumbersOnly(_priceSingleCtrl.text) ?? 0)
          : 0,
      precioClimaCop: controller.showPrecioClima
          ? (extractNumbersOnly(_priceAmbientCtrl.text) ?? 0)
          : controller.showPrecioUnico
          ? (extractNumbersOnly(_priceSingleCtrl.text) ?? 0)
          : 0,
      priceIsManualCold: controller.showPrecioFrio && _priceIsManualCold,
      priceIsManualAmbient: controller.showPrecioClima && _priceIsManualAmbient,
      priceIsManualSingle: controller.showPrecioUnico && _priceIsManualSingle,
    );
    if (_isEditing) {
      controller.updatePresentationFromDraft(widget.editIndex!, draft);
    } else {
      controller.addPresentationFromDraft(draft);
    }
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.85;
    final p = controller.baseUnitType.value;
    final dropdownLabel = presentationDropdownLabelForBaseUnit(p);
    final costLabel = _costPerPresentationCop > 0
        ? _costPerPresentationCop.toCOPCost
        : '—';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
                bottom: Radius.circular(16),
              ),
              child: ColoredBox(
                color: AppDesignColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SheetDragHandle(color: AppDesignColors.outlineVariant),
                    AddPresentationSheetHeader(
                      onClose: () => Get.back(),
                      title: _isEditing
                          ? 'Editar Presentación'
                          : 'Agregar Presentación',
                      subtitle: _isEditing
                          ? 'Actualice factor, márgenes y precios de venta'
                          : 'Configure una nueva unidad para las ventas del producto',
                    ),
                    Divider(color: AppDesignColors.divider, height: 1),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        children: [
                          const AddPresentationSheetLabel('PRESENTACIÓN'),
                          CustomDropdownHideUnderline<String>(
                            label: dropdownLabel,
                            hintText: 'Seleccione o busque presentación…',
                            initialValue: _selectedTemplateId,
                            items: _catalog
                                .map(
                                  (t) => DropdownMenuItem<String>(
                                    value: t.id,
                                    child: Text(t.label),
                                  ),
                                )
                                .toList(),
                            onChanged: _onTemplateChanged,
                          ),
                          const SizedBox(height: 16),
                          const AddPresentationSheetLabel(
                            'FACTOR DE CONVERSIÓN',
                          ),
                          CustomTextField(
                            controller: _conversionCtrl,
                            isNumber: true,
                            suffixText: _conversionSuffix,
                            validator: (_) => null,
                            onChanged: (_) => _onConversionFactorChanged(),
                          ),
                          const SizedBox(height: 16),
                          const AddPresentationSheetLabel('CÓDIGO DE BARRAS'),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: 8,
                            children: [
                              Expanded(
                                child: CustomTextField(
                                  controller: _barcodeCtrl,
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
                                        _barcodeCtrl.text = code;
                                      },
                                    ),
                                    icon: const Icon(Icons.qr_code_scanner),
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppDesignColors.primary,
                                      foregroundColor:
                                          AppDesignColors.onPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (controller.showPrecioFrio &&
                              controller.showPrecioClima)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 12,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const AddPresentationSheetLabel(
                                        'MARGEN CLIMA (%)',
                                      ),
                                      CustomTextField(
                                        controller: _marginAmbientCtrl,
                                        isNumber: true,
                                        suffixText: '%',
                                        validator: (_) => null,
                                        onChanged: (_) =>
                                            _onMarginPercentChanged(),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const AddPresentationSheetLabel(
                                        'MARGEN FRÍA (%)',
                                      ),
                                      CustomTextField(
                                        controller: _marginColdCtrl,
                                        isNumber: true,
                                        suffixText: '%',
                                        validator: (_) => null,
                                        onChanged: (_) =>
                                            _onMarginPercentChanged(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          else if (controller.showPrecioFrio) ...[
                            const AddPresentationSheetLabel('MARGEN FRÍA (%)'),
                            CustomTextField(
                              controller: _marginColdCtrl,
                              isNumber: true,
                              suffixText: '%',
                              validator: (_) => null,
                              onChanged: (_) => _onMarginPercentChanged(),
                            ),
                          ] else if (controller.showPrecioClima) ...[
                            const AddPresentationSheetLabel('MARGEN CLIMA (%)'),
                            CustomTextField(
                              controller: _marginAmbientCtrl,
                              isNumber: true,
                              suffixText: '%',
                              validator: (_) => null,
                              onChanged: (_) => _onMarginPercentChanged(),
                            ),
                          ] else ...[
                            const AddPresentationSheetLabel('MARGEN (%)'),
                            CustomTextField(
                              controller: _marginSingleCtrl,
                              isNumber: true,
                              suffixText: '%',
                              validator: (_) => null,
                              onChanged: (_) => _onMarginPercentChanged(),
                            ),
                          ],
                          const SizedBox(height: 16),
                          AddPresentationDynamicPricingSection(
                            priceColdController: _priceColdCtrl,
                            priceAmbientController: _priceAmbientCtrl,
                            priceSingleController: _priceSingleCtrl,
                            costPresentationCop: _costPerPresentationCop,
                            onPriceChanged: _onPriceChanged,
                          ),
                          const SizedBox(height: 16),
                          ListenableBuilder(
                            listenable: _priceFieldsListenable(),
                            builder: (context, _) => AddPresentationCostSummaryBar(
                              costPerPresentationLabel: costLabel,
                              avgMarginCopLabel: _avgMarginCopLabel,
                              showTrendUp: _showTrendUp,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    Divider(color: AppDesignColors.divider, height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          PrimaryButton(
                            label: _isEditing
                                ? 'Guardar cambios'
                                : 'Agregar Presentación',
                            icon: _isEditing ? Icons.save : Icons.add,
                            color: AppDesignColors.primary,
                            onPressed: _confirm,
                          ),
                          OutlinedPrimaryButton(
                            label: 'Cancelar',
                            icon: Icons.close,
                            color: AppDesignColors.primary,
                            onPressed: () => Get.back(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
