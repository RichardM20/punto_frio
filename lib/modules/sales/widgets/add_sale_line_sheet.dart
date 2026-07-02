import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Aplica [resolveQuickSaleLineAdd] en [SalesController]; `true` si no hace falta el sheet.
bool tryQuickAddSaleLineToCart(
  ProductModel product, {
  String? preselectedPresentationId,
  Temperature? preselectedTemperature,
}) {
  final sales = SalesController.to;
  QuickSaleLineAdd? add;
  if (preselectedPresentationId != null &&
      preselectedPresentationId.trim().isNotEmpty) {
    add = resolveQuickSaleLineAddForPresentation(
      product: product,
      presentationId: preselectedPresentationId.trim(),
      selectedOnSalesGrid: sales.selectedTemp.value,
      knownTemperature: preselectedTemperature,
    );
  }
  add ??= resolveQuickSaleLineAdd(
    product: product,
    selectedOnSalesGrid: sales.selectedTemp.value,
  );
  if (add == null) return false;

  sales.selectedTemp.value = add.temperature;
  sales.addToCart(
    product: product,
    temp: add.temperature,
    salePresentationId: add.salePresentationId,
    presentationDisplayName: add.presentationDisplayName,
    presentationConversionFactor: add.presentationConversionFactor,
    unitPriceCop: add.unitPriceCop,
  );
  return true;
}

/// Abre el bottom sheet para agregar una línea al carrito.
///
/// Si hay una sola presentación vendible, [tryQuickAddSaleLineToCart] y no se abre modal.
void openAddSaleLineSheet(
  ProductModel product, {
  String? preselectedPresentationId,
  Temperature? preselectedTemperature,
}) {
  SalesController.to.resetProductSearch();
  if (tryQuickAddSaleLineToCart(
    product,
    preselectedPresentationId: preselectedPresentationId,
    preselectedTemperature: preselectedTemperature,
  )) {
    return;
  }
  Get.bottomSheet<void>(
    AddSaleLineSheet(
      product: product,
      preselectedPresentationId: preselectedPresentationId,
      preselectedTemperature: preselectedTemperature,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

enum _SaleLineSheetStep { temperature, presentation }

/// Estado interno del flujo temperatura → presentación (ver [openAddSaleLineSheet]).
class AddSaleLineSheet extends StatefulWidget {
  const AddSaleLineSheet({
    super.key,
    required this.product,
    this.preselectedPresentationId,
    this.preselectedTemperature,
  });

  final ProductModel product;
  final String? preselectedPresentationId;
  final Temperature? preselectedTemperature;

  @override
  State<AddSaleLineSheet> createState() => _AddSaleLineSheetState();
}

class _AddSaleLineSheetState extends State<AddSaleLineSheet> {
  final SalesController _salesController = SalesController.to;

  late final bool _needsTemperatureStep;

  late _SaleLineSheetStep _step;
  Temperature? _temperature;
  String? _selectedPresentationId;

  bool get _hasPreselectedPresentation =>
      _selectedPresentationId != null && _selectedPresentationId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _needsTemperatureStep = saleLineNeedsTemperatureStep(widget.product);
    _selectedPresentationId = widget.preselectedPresentationId?.trim().isNotEmpty ==
            true
        ? widget.preselectedPresentationId!.trim()
        : null;
    if (_needsTemperatureStep) {
      _step = _SaleLineSheetStep.temperature;
      _tryAutoConfirmFromShortcutTemperature();
    } else {
      _step = _SaleLineSheetStep.presentation;
      _temperature = defaultTemperatureForSale(widget.product);
    }
  }

  /// Atajo con presentación + temperatura: confirma sin paso intermedio (modo dual).
  void _tryAutoConfirmFromShortcutTemperature() {
    final preTemp = widget.preselectedTemperature;
    if (preTemp == null || !_hasPreselectedPresentation) return;

    final pick = salePresentationPickById(
      product: widget.product,
      temperature: preTemp,
      presentationId: _selectedPresentationId!,
    );
    if (pick == null) return;

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _temperature = preTemp;
      _confirmConfigurable(pick);
    });
  }

  void _advanceToPresentation() {
    setState(() => _step = _SaleLineSheetStep.presentation);
  }

  void _goBackToPreviousStep() {
    if (!_needsTemperatureStep) return;
    setState(() => _step = _SaleLineSheetStep.temperature);
  }

  void _confirmConfigurable(SalePresentationPick pick) {
    final temp = _temperature!;
    _salesController.selectedTemp.value = temp;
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

  void _onTemperatureSelected(Temperature temperature) {
    setState(() => _temperature = temperature);
    if (_hasPreselectedPresentation) {
      final pick = salePresentationPickById(
        product: widget.product,
        temperature: temperature,
        presentationId: _selectedPresentationId!,
      );
      if (pick != null) {
        0.1.delay(() => _confirmConfigurable(pick));
        return;
      }
    }
    0.1.delay(() => _advanceToPresentation());
  }

  @override
  Widget build(BuildContext context) {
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
            color: AppDesignColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetDragHandle(color: AppDesignColors.outlineVariant),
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
                              style: AppDesignTextStyles.extraBoldInter18(
                                AppDesignColors.onSurface,
                              ),
                            ),
                            LabeledRichText(
                              label: 'Selecciona para ',
                              value: name.capitalizeFirst ?? name,
                              labelStyle: AppDesignTextStyles.regularInter14(
                                AppDesignColors.onSurface.withValues(
                                  alpha: 0.55,
                                ),
                              ),
                              valueStyle: AppDesignTextStyles.extraBoldInter14(
                                AppDesignColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_step == _SaleLineSheetStep.presentation)
                        IconButton(
                          tooltip: 'Cerrar',
                          onPressed: () => Get.back<void>(),
                          icon: Icon(
                            Icons.close,
                            color: AppDesignColors.onSurface,
                          ),
                        ),
                    ],
                  ),
                ),

                Expanded(child: _buildStepBody()),

                _footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody() {
    if (_step == _SaleLineSheetStep.temperature) {
      return TemperatureBody(
        temperature: _temperature,
        onTemperatureSelected: _onTemperatureSelected,
      );
    }

    return ConfigurablePresentationBody(
      product: widget.product,
      temperature: _temperature!,
      selectedPresentationId: _selectedPresentationId,
      onPresentationSelected: (pick) {
        setState(() => _selectedPresentationId = pick.id);
        0.1.delay(() => _confirmConfigurable(pick));
      },
    );
  }

  Widget _footer() {
    if (_step == _SaleLineSheetStep.temperature) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Center(
          child: TextButton(
            onPressed: Get.back,
            child: Text(
              'Cancelar',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurface.withValues(alpha: 0.55),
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
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: AppDesignColors.primary,
            ),
            label: Text(
              'Cambiar temperatura',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
