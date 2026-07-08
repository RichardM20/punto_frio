import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/add_purchase_line/configurable_purchase_presentation_body.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/add_purchase_line/purchase_line_quantity_cost_row.dart';

/// Abre el sheet de surtido (configurable y legacy usan el mismo modal).
void openAddPurchaseLineSheet(
  ProductModel product, {
  int? editCartIndex,
  int? initialQuantity,
  int? initialCostCop,
  String? initialPresentationId,
}) {
  Get.bottomSheet<void>(
    AddPurchaseLineSheet(
      product: product,
      editCartIndex: editCartIndex,
      initialQuantity: initialQuantity,
      initialCostCop: initialCostCop,
      initialPresentationId: initialPresentationId,
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Sheet para surtir: presentación configurable o legacy + cantidad + costo.
class AddPurchaseLineSheet extends StatefulWidget {
  const AddPurchaseLineSheet({
    super.key,
    required this.product,
    this.editCartIndex,
    this.initialQuantity,
    this.initialCostCop,
    this.initialPresentationId,
  });

  final ProductModel product;
  final int? editCartIndex;
  final int? initialQuantity;
  final int? initialCostCop;
  final String? initialPresentationId;

  @override
  State<AddPurchaseLineSheet> createState() => _AddPurchaseLineSheetState();
}

class _AddPurchaseLineSheetState extends State<AddPurchaseLineSheet> {
  final _purchase = PurchaseController.to;
  final _qtyController = TextEditingController(text: '1');
  final _costController = TextEditingController();

  SalePresentationPick? _selected;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    final editQty = widget.initialQuantity;
    if (editQty != null && editQty > 0) {
      _qtyController.text = '$editQty';
    }
    final editCost = widget.initialCostCop;
    if (editCost != null && editCost > 0) {
      _costController.text = editCost.toString();
    }
    final initialId = widget.initialPresentationId?.trim();
    if (initialId != null && initialId.isNotEmpty) {
      for (final pick in purchasePresentationPicks(widget.product)) {
        if (pick.id == initialId) {
          _selected = pick;
          _selectedId = pick.id;
          break;
        }
      }
    }
    if (_selected == null) {
      final sole = solePurchasePresentationPick(widget.product);
      if (sole != null) {
        _selected = sole;
        _selectedId = sole.id;
      }
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _costController.dispose();
    super.dispose();
  }

  bool get _canConfirm => _selected != null && _selectedId != null;

  void _decreaseQty() {
    setState(() => bumpQuantityController(_qtyController, -1));
  }

  void _increaseQty() {
    setState(() => bumpQuantityController(_qtyController, 1));
  }

  void _onQtyEditingComplete() {
    normalizeQuantityController(_qtyController);
  }

  void _confirm() {
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    final cost = extractNumbersOnly(_costController.text) ?? 0;
    if (qty <= 0 || cost <= 0) {
      CustomSnackbar.showError(
        title: 'Compra',
        message: 'Indica cantidad y costo total de la entrada.',
      );
      return;
    }

    final pick = _selected;
    if (pick == null) return;

    final line = CartItemModel(
      product: widget.product,
      unitType: UnitType.unit,
      temperature: Temperature.ambient,
      quantity: qty,
      cost: cost,
      salePresentationId: pick.id,
      presentationDisplayName: pick.name,
      presentationConversionFactor: pick.conversionFactor,
    );

    final editIndex = widget.editCartIndex;
    if (editIndex != null) {
      _purchase.updatePurchaseLineAt(editIndex, line);
    } else {
      _purchase.addConfigurableProductToPurchase(
        product: widget.product,
        salePresentationId: pick.id,
        presentationDisplayName: pick.name,
        presentationConversionFactor: pick.conversionFactor,
        quantity: qty,
        costCop: cost,
      );
    }
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;
    final name = widget.product.name.capitalizeFirst ?? widget.product.name;
    final isEdit = widget.editCartIndex != null;
    final usesWide = PlatformLayout.usesWideLayoutForContext(context);
    final sheetMaxW = usesWide ? LayoutService.bottomSheetMaxW(context) : null;

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: maxH,
              maxWidth: sheetMaxW ?? double.infinity,
            ),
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
                                isEdit ? 'Editar línea' : 'Surtir producto',
                                style: AppDesignTextStyles.extraBoldInter18(),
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
                        IconButton(
                          tooltip: 'Cerrar',
                          onPressed: () => Get.back<void>(),
                          icon: Icon(Icons.close, color: AppDesignColors.onSurface),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ConfigurablePurchasePresentationBody(
                      product: widget.product,
                      selectedPresentationId: _selectedId,
                      onPresentationSelected: (pick) {
                        setState(() {
                          _selected = pick;
                          _selectedId = pick.id;
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PurchaseLineQuantityCostRow(
                          quantityStepper: LabeledQuantityStepper(
                            controller: _qtyController,
                            unitSuffix: presentationQuantitySuffix(
                              _selected?.name,
                            ),
                            onDecrease: _decreaseQty,
                            onIncrease: _increaseQty,
                            onQuantityChanged: (_) {},
                            onEditingComplete: _onQtyEditingComplete,
                          ),
                          costField: PriceInputField(
                            controller: _costController,
                            labelText: 'COSTO TOTAL (COP)',
                            hintText: 'Ej: 50000',
                            validator: (_) => null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: isEdit
                              ? 'Guardar cambios'
                              : 'Agregar al carrito',
                          icon: isEdit ? Icons.check : Icons.add_shopping_cart,
                          color: AppDesignColors.primary,
                          onPressed: _canConfirm ? _confirm : null,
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
