import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  Widget build(BuildContext context) {
    return AlertDialog(
            title: Text('Surtir ${widget.product.name}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<UnitType>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(labelText: 'Presentación'),
                  items: UnitType.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.label)),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => selectedType = val!),
                ),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Cantidad'),
                ),
                // --- NUEVO CAMPO DE COSTO ---
                TextField(
                  controller: costController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Costo total de esta entrada',
                    prefixText: '\$ ',
                    hintText: 'Ej: 50000',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: Get.back,
                child: const Text('CANCELAR'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                onPressed: () {
                  final int qty = int.tryParse(qtyController.text) ?? 0;
                  final int cost = int.tryParse(costController.text) ?? 0;

                  if (qty > 0) {
                    // Pasamos el costo al controlador
                    controller.addProductToPurchase(
                      widget.product,
                      selectedType,
                      qty,
                      cost,
                    );
                    Get.back();
                  }
                },
                child: const Text(
                  'AGREGAR',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
  }
}