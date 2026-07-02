import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/controllers/purchase_controller.dart';
import 'package:punto_frio_donde_angel/modules/purchase/widgets/add_purchase_line/configurable_purchase_presentation_body.dart';

/// Abre el sheet de surtido (configurable y legacy usan el mismo modal).
void openAddPurchaseLineSheet(ProductModel product) {
  Get.bottomSheet<void>(
    AddPurchaseLineSheet(product: product),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Sheet para surtir: presentación configurable o legacy + cantidad + costo.
class AddPurchaseLineSheet extends StatefulWidget {
  const AddPurchaseLineSheet({super.key, required this.product});

  final ProductModel product;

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
    final sole = solePurchasePresentationPick(widget.product);
    if (sole != null) {
      _selected = sole;
      _selectedId = sole.id;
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
    _purchase.addConfigurableProductToPurchase(
      product: widget.product,
      salePresentationId: pick.id,
      presentationDisplayName: pick.name,
      presentationConversionFactor: pick.conversionFactor,
      quantity: qty,
      costCop: cost,
    );
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.72;
    final name = widget.product.name.capitalizeFirst ?? widget.product.name;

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
                                'Surtir producto',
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
                        LabeledQuantityStepper(
                          controller: _qtyController,
                          unitSuffix: presentationQuantitySuffix(
                            _selected?.name,
                          ),
                          onDecrease: _decreaseQty,
                          onIncrease: _increaseQty,
                          onQuantityChanged: _onQtyChanged,
                          onEditingComplete: _onQtyEditingComplete,
                        ),
                        const SizedBox(height: 12),
                        PriceInputField(
                          controller: _costController,
                          labelText: 'COSTO TOTAL (COP)',
                          hintText: 'Ej: 50000',
                          validator: (_) => null,
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          label: 'Agregar al carrito',
                          icon: Icons.add_shopping_cart,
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
    );
  }
}
