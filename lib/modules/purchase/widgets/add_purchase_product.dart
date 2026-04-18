import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/utils/input_formatters.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/purchase/purchase.dart';

class AddPurchaseProduct extends StatefulWidget {
  const AddPurchaseProduct({super.key, required this.product});
  final ProductModel product;

  @override
  State<AddPurchaseProduct> createState() => _AddPurchaseProductState();
}

class _AddPurchaseProductState extends State<AddPurchaseProduct> {
  late final TextEditingController qtyController;
  late final TextEditingController costController;
  late UnitType selectedType;
  final controller = PurchaseController.to;

  @override
  void initState() {
    super.initState();
    qtyController = TextEditingController();
    costController = TextEditingController();
    selectedType = UnitType.box;
  }

  @override
  void dispose() {
    qtyController.dispose();
    costController.dispose();
    super.dispose();
  }

  void _addProductToPurchase() {
    final int qty = int.tryParse(qtyController.text) ?? 0;
    final int cost = extractNumbersOnly(costController.text) ?? 0;
    if (qty <= 0) return;
    controller.addProductToPurchase(widget.product, selectedType, qty, cost);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: LayoutService.dialogMaxWidth(context),
        vertical: 24,
      ),
      backgroundColor: Colors.white,
      title: Text(
        'Surtir ${widget.product.name}',
        style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
      ),
      content: Column(
        spacing: 12,
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomDropdownHideUnderline<UnitType>(
            initialValue: selectedType,
            label: 'Presentación',
            items: UnitType.values
                .map((e) => DropdownMenuItem(value: e, child: Text(e.label)))
                .toList(),
            onChanged: (val) => setState(() => selectedType = val!),
          ),
          CustomTextField(
            controller: qtyController,
            isNumber: true,
            label: 'Cantidad',
          ),
          PriceInputField(
            padding: EdgeInsets.zero,
            controller: costController,
            labelText: 'Costo total de esta entrada',
            hintText: 'Ej: 50000',
          ),
        ],
      ),
      actions: [
        SizedBox(
          width: 140,
          child: PrimaryButton(
            label: 'AGREGAR',
            icon: Icons.add_shopping_cart,
            onPressed: _addProductToPurchase,
          ),
        ),

        SizedBox(
          width: 140,
          child: OutlinedPrimaryButton(
            label: 'CANCELAR',
            icon: Icons.close,
            onPressed: Get.back,
          ),
        ),
      ],
    );
  }
}
