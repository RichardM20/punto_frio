import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Aplica [resolveQuickSaleLineAdd] en [SalesController]; `true` si no hace falta el sheet.
bool tryQuickAddSaleLineToCart(ProductModel product) {
  final sales = SalesController.to;
  final add = resolveQuickSaleLineAdd(
    product: product,
    selectedOnSalesGrid: sales.selectedTemp.value,
  );
  if (add == null) return false;

  sales.selectedTemp.value = add.temperature;
  sales.selectedType.value = add.unitType;
  if (add.isConfigurable) {
    sales.addToCart(
      product: product,
      temp: add.temperature,
      salePresentationId: add.salePresentationId,
      presentationDisplayName: add.presentationDisplayName,
      presentationConversionFactor: add.presentationConversionFactor,
      unitPriceCop: add.unitPriceCop,
    );
  } else {
    sales.addToCart(
      product: product,
      type: add.unitType,
      temp: add.temperature,
    );
  }
  return true;
}

/// Abre el bottom sheet para agregar una línea al carrito desde la grilla de ventas.
///
/// Si hay una sola presentación vendible, [tryQuickAddSaleLineToCart] y no se abre modal.
void openAddSaleLineSheet(ProductModel product) {
  if (tryQuickAddSaleLineToCart(product)) return;
  Get.bottomSheet<void>(
    AddSaleLineSheet(product: product),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

enum _SaleLineSheetStep { temperature, presentation }

/// Estado interno del flujo temperatura → presentación (ver [openAddSaleLineSheet]).
class AddSaleLineSheet extends StatefulWidget {
  const AddSaleLineSheet({super.key, required this.product});

  final ProductModel product;

  @override
  State<AddSaleLineSheet> createState() => _AddSaleLineSheetState();
}

class _AddSaleLineSheetState extends State<AddSaleLineSheet> {
  final SalesController _salesController = SalesController.to;

  late final bool _isConfigurable;
  late final bool _needsTemperatureStep;

  late _SaleLineSheetStep _step;
  Temperature? _temperature;
  UnitType? _unit;
  String? _selectedPresentationId;

  @override
  void initState() {
    super.initState();
    _isConfigurable = isConfigurableSaleProduct(widget.product);
    _needsTemperatureStep = saleLineNeedsTemperatureStep(widget.product);
    if (_needsTemperatureStep) {
      _step = _SaleLineSheetStep.temperature;
    } else {
      _step = _SaleLineSheetStep.presentation;
      _temperature = defaultTemperatureForSale(widget.product);
    }
  }

  void _advanceToPresentation() {
    setState(() => _step = _SaleLineSheetStep.presentation);
  }

  void _goBackToPreviousStep() {
    if (!_needsTemperatureStep) return;
    setState(() => _step = _SaleLineSheetStep.temperature);
  }

  void _confirmLegacy(UnitType unit) {
    final temp = _temperature!;
    _salesController.selectedTemp.value = temp;
    _salesController.selectedType.value = unit;
    _salesController.addToCart(product: widget.product, type: unit, temp: temp);
    Get.back<void>();
  }

  void _confirmConfigurable(SalePresentationPick pick) {
    final temp = _temperature!;
    _salesController.selectedTemp.value = temp;
    _salesController.selectedType.value = UnitType.unit;
    _salesController.addToCart(
      product: widget.product,
      temp: temp,
      salePresentationId: pick.id,
      presentationDisplayName: pick.name,
      presentationConversionFactor: pick.conversionFactor,
      unitPriceCop: pick.priceCop,
    );
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final screenH = MediaQuery.sizeOf(context).height;
    final maxH = _step == _SaleLineSheetStep.temperature
        ? screenH * 0.41
        : screenH * 0.52;
    final name = widget.product.name.capitalizeFirst!;

    return SafeArea(
      child: AnimatedContainer(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        constraints: BoxConstraints(maxHeight: maxH),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(12),
            bottom: Radius.circular(12),
          ),
          child: ColoredBox(
            color: cs.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetDragHandle(color: cs.outlineVariant),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    4,
                    _step == _SaleLineSheetStep.presentation ? 4 : 20,
                    8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          spacing: 6,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _step == _SaleLineSheetStep.temperature
                                  ? 'Temperatura'
                                  : 'Presentación',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: cs.onSurface,
                              ),
                            ),
                            LabeledRichText(
                              label: 'Selecciona para ',
                              value: name.capitalizeFirst ?? name,
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: cs.onSurface.withValues(alpha: 0.55),
                                fontWeight: FontWeight.w500,
                              ),
                              valueStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_step == _SaleLineSheetStep.presentation)
                        IconButton(
                          tooltip: 'Cerrar',
                          onPressed: () => Get.back<void>(),
                          icon: Icon(Icons.close, color: cs.onSurface),
                        ),
                    ],
                  ),
                ),

                Expanded(child: _buildStepBody(cs)),

                _footer(cs, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody(ColorScheme cs) {
    if (_step == _SaleLineSheetStep.temperature) {
      return TemperatureBody(
        temperature: _temperature,
        onTemperatureSelected: (temperature) {
          setState(() => _temperature = temperature);
          0.3.delay(() => _advanceToPresentation());
        },
      );
    }

    if (_isConfigurable) {
      return ConfigurablePresentationBody(
        product: widget.product,
        temperature: _temperature!,
        selectedPresentationId: _selectedPresentationId,
        onPresentationSelected: (pick) {
          setState(() => _selectedPresentationId = pick.id);
          0.3.delay(() => _confirmConfigurable(pick));
        },
      );
    }

    return PresentationBody(
      temperature: _temperature,
      product: widget.product,
      unit: _unit,
      onUnitSelected: (unit) {
        setState(() => _unit = unit);
        0.3.delay(() => _confirmLegacy(unit));
      },
    );
  }

  Widget _footer(ColorScheme cs, ThemeData theme) {
    if (_step == _SaleLineSheetStep.temperature) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Center(
          child: TextButton(
            onPressed: Get.back,
            child: Text(
              'Cancelar',
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    if (!_needsTemperatureStep) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextButton.icon(
            onPressed: _goBackToPreviousStep,
            icon: Icon(Icons.arrow_back_rounded, size: 20, color: cs.primary),
            label: Text(
              'Cambiar temperatura',
              style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
