import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/presentation_enum.dart';
import 'package:punto_frio_donde_angel/data/models/product_model.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class InventoryPage extends GetView<InventoryController> {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario de Cervezas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.low_priority),
            onPressed: () {
              // Aquí filtraremos visualmente los de bajo stock
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Colors.red),
            onPressed: () async {
              await AuthController.to.logout();
              Get.offAndToNamed(Routes.LOGIN);
            },
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LayoutService.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FinancialAccountsSection(),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.products.isEmpty) {
                    return const Center(
                      child: Text('No hay productos registrados aún.'),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final int crossAxisCount =
                          LayoutService.crossAxisCountForWidth(
                            constraints.maxWidth,
                          );

                      return GridView.builder(
                        padding: const EdgeInsets.only(
                          left: 10,
                          right: 10,
                          top: 10,
                          bottom: 80,
                        ),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 1,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: controller.products.length,
                        itemBuilder: (context, index) {
                          final product = controller.products[index];
                          return CardInventoryProduct(product: product);
                        },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.toNamed(Routes.PRODUCTFORMPAGE);
        },
        label: const Text('Nueva Cerveza'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}

class CardInventoryProduct extends StatelessWidget {
  const CardInventoryProduct({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final needsRestock = product.needsRestock;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        Card(
          margin: EdgeInsets.zero,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: needsRestock
                ? const BorderSide(color: Colors.red, width: 2)
                : BorderSide.none,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.sports_bar_outlined, size: 44, color: Colors.amber),
                const SizedBox(height: 6),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  'Total: ${product.stockUnits} und.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                _stockLine(UnitType.box.label, product.stockBoxes),
                _stockLine(UnitType.sixpack.label, product.stockSixpacks),
                _stockLine(UnitType.unit.label, product.stockLooseUnits),
              ],
            ),
          ),
        ),
        if (needsRestock)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.red.shade700,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Text(
                  'REABASTECER',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _stockLine(String label, int count) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        '$label: $count',
        style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
        textAlign: TextAlign.center,
      ),
    );
  }
}
