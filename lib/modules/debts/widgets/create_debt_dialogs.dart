import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/debts/controllers/create_debt_controller.dart';
import 'package:punto_frio_donde_angel/modules/debts/widgets/add_debt_line_sheet.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';

/// Elige un producto configurable y abre el sheet de línea de fiado.
Future<void> showAddDebtLineDialog({
  required void Function(CreateDebtLineInput line) onLineAdded,
}) async {
  final products = configurableProductsForDebt(
    InventoryController.to.products,
  );
  if (products.isEmpty) {
    CustomSnackbar.showInfo(
      title: 'Productos',
      message:
          'No hay productos configurables con presentaciones. '
          'Configúralos en Inventario → Productos.',
    );
    return;
  }

  if (products.length == 1) {
    openAddDebtLineSheet(product: products.first, onLineAdded: onLineAdded);
    return;
  }

  await Get.bottomSheet<void>(
    _PickDebtProductSheet(
      products: products,
      onProduct: (product) {
        Get.back<void>();
        openAddDebtLineSheet(product: product, onLineAdded: onLineAdded);
      },
    ),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    enableDrag: true,
  );
}

/// Diálogo para agregar línea al borrador de [CreateDebtController].
Future<void> showCreateDebtAddLineDialog() {
  return showAddDebtLineDialog(onLineAdded: CreateDebtController.to.addLine);
}

class _PickDebtProductSheet extends StatefulWidget {
  const _PickDebtProductSheet({
    required this.products,
    required this.onProduct,
  });

  final List<ProductModel> products;
  final void Function(ProductModel product) onProduct;

  @override
  State<_PickDebtProductSheet> createState() => _PickDebtProductSheetState();
}

class _PickDebtProductSheetState extends State<_PickDebtProductSheet> {
  final _searchC = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  List<ProductModel> get _filtered {
    final q = foldSpanishSearch(_query);
    if (q.isEmpty) return widget.products;
    return widget.products
        .where((p) => foldSpanishSearch(p.name).contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.55;
    final filtered = _filtered;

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
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Elegir producto',
                            style: AppDesignTextStyles.extraBoldInter18(
                              AppDesignColors.onSurface,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Get.back<void>(),
                          icon: Icon(Icons.close, color: AppDesignColors.onSurface),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CustomTextField(
                      controller: _searchC,
                      labelText: 'Buscar por nombre',
                      onChanged: (v) => setState(() => _query = v),
                      validator: (_) => null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Text(
                              'Sin coincidencias',
                              style: AppDesignTextStyles.regularInter14(
                                AppDesignColors.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final p = filtered[index];
                              return ListTile(
                                title: Text(
                                  p.name,
                                  style: AppDesignTextStyles.semiboldInter14(
                                    AppDesignColors.onSurface,
                                  ),
                                ),
                                subtitle: Text(
                                  debtProductStockLabel(p),
                                  style: AppDesignTextStyles.regularInter12(
                                    AppDesignColors.onSurfaceVariant,
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onTap: () => widget.onProduct(p),
                              );
                            },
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
