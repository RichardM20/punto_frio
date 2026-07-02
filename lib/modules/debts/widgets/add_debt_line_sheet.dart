import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

enum _DebtLineSheetStep { temperature, presentation, details }

/// Abre el sheet para agregar una línea configurable al fiado.
void openAddDebtLineSheet({
  required ProductModel product,
  required void Function(CreateDebtLineInput line) onLineAdded,
}) {
  Get.bottomSheet<void>(
    AddDebtLineSheet(product: product, onLineAdded: onLineAdded),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Sheet: temperatura (si aplica) → presentación → cantidad y precio pactado.
class AddDebtLineSheet extends StatefulWidget {
  const AddDebtLineSheet({
    super.key,
    required this.product,
    required this.onLineAdded,
  });

  final ProductModel product;
  final void Function(CreateDebtLineInput line) onLineAdded;

  @override
  State<AddDebtLineSheet> createState() => _AddDebtLineSheetState();
}

class _AddDebtLineSheetState extends State<AddDebtLineSheet> {
  late final bool _needsTemperatureStep;
  late _DebtLineSheetStep _step;
  Temperature? _temperature;
  SalePresentationPick? _pick;
  String? _selectedPresentationId;

  /// Una sola presentación con precio: se omite el paso de selección.
  bool _skippedPresentationStep = false;

  final _qtyController = TextEditingController(text: '1');
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _needsTemperatureStep = saleLineNeedsTemperatureStep(widget.product);
    if (_needsTemperatureStep) {
      _step = _DebtLineSheetStep.temperature;
    } else {
      _temperature = defaultTemperatureForSale(widget.product);
      _applyStepAfterTemperatureResolved();
    }
  }

  /// Tras fijar temperatura: si hay una sola presentación, ir a cantidad/precio.
  void _applyStepAfterTemperatureResolved() {
    final temp = _temperature;
    if (temp == null) return;
    final sole = soleSalePresentationPick(
      product: widget.product,
      temperature: temp,
    );
    if (sole != null) {
      _skippedPresentationStep = true;
      _pick = sole;
      _selectedPresentationId = sole.id;
      _step = _DebtLineSheetStep.details;
      if (sole.priceCop > 0) {
        _priceController.text = sole.priceCop.toString();
      }
    } else {
      _skippedPresentationStep = false;
      _step = _DebtLineSheetStep.presentation;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _advanceToPresentation() {
    setState(() {
      _skippedPresentationStep = false;
      _step = _DebtLineSheetStep.presentation;
    });
  }

  void _advanceToDetails(
    SalePresentationPick pick, {
    bool skippedPresentation = false,
  }) {
    setState(() {
      _skippedPresentationStep = skippedPresentation;
      _pick = pick;
      _selectedPresentationId = pick.id;
      _step = _DebtLineSheetStep.details;
      if (pick.priceCop > 0) {
        _priceController.text = pick.priceCop.toString();
      }
    });
  }

  void _goBackFromDetails() {
    if (_skippedPresentationStep) {
      if (_needsTemperatureStep) {
        setState(() {
          _skippedPresentationStep = false;
          _pick = null;
          _selectedPresentationId = null;
          _step = _DebtLineSheetStep.temperature;
        });
      }
      return;
    }
    _advanceToPresentation();
  }

  void _goBackToTemperature() {
    if (!_needsTemperatureStep) return;
    setState(() => _step = _DebtLineSheetStep.temperature);
  }

  void _decreaseQty() {
    setState(() => bumpQuantityController(_qtyController, -1));
  }

  void _increaseQty() {
    setState(() => bumpQuantityController(_qtyController, 1));
  }

  void _onQtyChanged(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed != null && parsed >= 1) {
      setState(() => _qtyController.text = '$parsed');
    }
  }

  void _onQtyEditingComplete() {
    setState(() => normalizeQuantityController(_qtyController));
  }

  void _confirm() {
    final pick = _pick;
    final temp = _temperature;
    if (pick == null || temp == null) return;

    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final price = extractNumbersOnly(_priceController.text) ?? 0;
    if (qty <= 0) {
      CustomSnackbar.showError(
        title: 'Cuenta por cobrar',
        message: 'Indica una cantidad mayor a cero.',
      );
      return;
    }
    if (price <= 0) {
      CustomSnackbar.showError(
        title: 'Cuenta por cobrar',
        message: 'Indica un precio pactado mayor a cero.',
      );
      return;
    }

    widget.onLineAdded(
      CreateDebtLineInput(
        product: widget.product,
        temperature: temp,
        salePresentationId: pick.id,
        presentationDisplayName: pick.name,
        presentationConversionFactor: pick.conversionFactor,
        quantity: qty,
        unitPriceCop: price,
      ),
    );
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;
    final name = widget.product.name.capitalizeFirst ?? widget.product.name;

    String title;
    switch (_step) {
      case _DebtLineSheetStep.temperature:
        title = 'Temperatura';
      case _DebtLineSheetStep.presentation:
        title = 'Presentación';
      case _DebtLineSheetStep.details:
        title = 'Cantidad y precio';
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
              bottom: Radius.circular(16),
            ),
            child: ColoredBox(
              color: AppDesignColors.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SheetDragHandle(color: AppDesignColors.outlineVariant),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: AppDesignTextStyles.extraBoldInter18(
                                  AppDesignColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                name,
                                style: AppDesignTextStyles.semiboldInter14(
                                  AppDesignColors.onSurfaceMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_step != _DebtLineSheetStep.temperature)
                          IconButton(
                            tooltip: 'Cerrar',
                            onPressed: () => Get.back<void>(),
                            icon: Icon(Icons.close, color: AppDesignColors.onSurface),
                          ),
                      ],
                    ),
                  ),
                  Expanded(child: _buildStepBody()),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepBody() {
    switch (_step) {
      case _DebtLineSheetStep.temperature:
        return TemperatureBody(
          temperature: _temperature,
          onTemperatureSelected: (temperature) {
            setState(() => _temperature = temperature);
            0.3.delay(() {
              final sole = soleSalePresentationPick(
                product: widget.product,
                temperature: temperature,
              );
              if (sole != null) {
                _advanceToDetails(sole, skippedPresentation: true);
              } else {
                _advanceToPresentation();
              }
            });
          },
        );
      case _DebtLineSheetStep.presentation:
        return ConfigurablePresentationBody(
          product: widget.product,
          temperature: _temperature!,
          selectedPresentationId: _selectedPresentationId,
          onPresentationSelected: (pick) {
            setState(() => _selectedPresentationId = pick.id);
            _advanceToDetails(pick, skippedPresentation: false);
          },
        );
      case _DebtLineSheetStep.details:
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_pick != null)
                Text(
                  '${_pick!.name} · ${saleTemperatureLabelForDisplay(product: widget.product, temperature: _temperature!)}',
                  style: AppDesignTextStyles.semiboldInter13(
                    AppDesignColors.onSurfaceMuted,
                  ),
                ),
              const SizedBox(height: 12),
              LabeledQuantityStepper(
                controller: _qtyController,
                unitSuffix: presentationQuantitySuffix(_pick?.name),
                onDecrease: _decreaseQty,
                onIncrease: _increaseQty,
                onQuantityChanged: _onQtyChanged,
                onEditingComplete: _onQtyEditingComplete,
              ),
              const SizedBox(height: 12),
              PriceInputField(
                controller: _priceController,
                labelText: 'PRECIO PACTADO (COP)',
                hintText: 'Ej: 5000',
                validator: (_) => null,
              ),
              const SizedBox(height: 8),
              Text(
                'Precio por unidad de la presentación elegida (puedes ajustarlo al pactar con el cliente).',
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildFooter() {
    if (_step == _DebtLineSheetStep.temperature) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: Center(
          child: TextButton(
            onPressed: () => Get.back<void>(),
            child: Text(
              'Cancelar',
              style: AppDesignTextStyles.semiboldInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      );
    }

    if (_step == _DebtLineSheetStep.presentation) {
      if (!_needsTemperatureStep) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
        child: TextButton.icon(
          onPressed: _goBackToTemperature,
          icon: Icon(Icons.arrow_back_rounded, size: 20, color: AppDesignColors.primary),
          label: Text(
            'Cambiar temperatura',
            style: AppDesignTextStyles.semiboldInter14(AppDesignColors.primary),
          ),
        ),
      );
    }

    final showBack = !_skippedPresentationStep || _needsTemperatureStep;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showBack)
            Row(
              children: [
                TextButton.icon(
                  onPressed: _goBackFromDetails,
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: 20,
                    color: AppDesignColors.primary,
                  ),
                  label: Text(
                    _skippedPresentationStep
                        ? 'Cambiar temperatura'
                        : 'Cambiar presentación',
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          if (showBack) const SizedBox(height: 4),
          PrimaryButton(
            label: 'Agregar a la cuenta',
            icon: Icons.add,
            color: AppDesignColors.primary,
            onPressed: _pick != null ? _confirm : null,
          ),
        ],
      ),
    );
  }
}
