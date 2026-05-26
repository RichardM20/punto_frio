import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/inventory/inventory.dart';

/// Tarjeta de producto en inventario: diseño unificado para configurables y legacy.
///
/// Muestra nombre, stock, presentaciones de venta y tabla de precios adaptada
/// al `pricingUiMode` del producto (single / coldOnly / ambientOnly / dual).
class CardInventoryProduct extends StatelessWidget {
  const CardInventoryProduct({
    super.key,
    required this.product,
    this.expandInGridCell = true,
  });

  final ProductModel product;
  final bool expandInGridCell;

  @override
  Widget build(BuildContext context) {
    final needsRestock = product.needsRestock;

    final card = Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: needsRestock
            ? const BorderSide(color: AppDesignColors.error, width: 2)
            : const BorderSide(color: AppDesignColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      color: AppDesignColors.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = _CardContent(product: product);

          if (expandInGridCell) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(14, needsRestock ? 18 : 14, 14, 14),
              child: content,
            );
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(14, needsRestock ? 18 : 14, 14, 14),
            child: content,
          );
        },
      ),
    );

    return Stack(
      fit: expandInGridCell ? StackFit.expand : StackFit.loose,
      clipBehavior: Clip.none,
      children: [
        if (expandInGridCell) Positioned.fill(child: card) else card,
        if (needsRestock)
          Positioned(
            top: 4,
            right: 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppDesignColors.error,
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  'REABASTECER',
                  style: TextStyle(
                    color: AppDesignColors.onError,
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
}

class _CardContent extends StatelessWidget {
  const _CardContent({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final rows = buildPresentationPriceRows(product);
    final mode = product.pricingUiMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        CardProductHeader(product: product),
        const SizedBox(height: 10),
        CardProductStockRow(product: product),
        const SizedBox(height: 12),
        const Divider(height: 1, thickness: 1, color: AppDesignColors.divider),
        const SizedBox(height: 12),
        CardProductPriceSection(rows: rows, mode: mode),
      ],
    );
  }
}
