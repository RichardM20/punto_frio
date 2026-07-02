import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Tarjeta de línea del carrito en la pantalla de venta.
class BuildCartItem extends StatefulWidget {
  const BuildCartItem({super.key, required this.item, required this.index});

  final CartItemModel item;
  final int index;

  @override
  State<BuildCartItem> createState() => _BuildCartItemState();
}

class _BuildCartItemState extends State<BuildCartItem> {
  late final TextEditingController _qtyController;
  final SalesController _controller = SalesController.to;

  @override
  void initState() {
    super.initState();
    _qtyController = TextEditingController(text: '${widget.item.quantity}');
  }

  @override
  void didUpdateWidget(BuildCartItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = '${widget.item.quantity}';
    if (_qtyController.text != next) {
      _qtyController.text = next;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final index = widget.index;
    final suffix = cartQuantityFieldSuffix(item);
    final unitHint = cartLineUnitPriceHint(item);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppDesignColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              spacing: 4,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: AppDesignTextStyles.boldInter16(
                    AppDesignColors.onSurface,
                  ).copyWith(height: 1.25),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  cartLineSubtitle(item),
                  style: AppDesignTextStyles.regularInter13(
                    AppDesignColors.onSurfaceVariant,
                  ),
                ),
                if (unitHint.isNotEmpty)
                  Text(
                    unitHint,
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariantLight,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              QuantityStepper(
                controller: _qtyController,
                unitSuffix: suffix,
                onDecrease: () => _controller.decreaseQuantity(index),
                onIncrease: () => _controller.increaseCartLineQuantity(index),
                onQuantityChanged: (v) =>
                    _controller.updateCartLineQuantityFromInput(index, v),
                onEditingComplete: () =>
                    _controller.updateCartLineQuantityFromInput(
                      index,
                      _qtyController.text,
                    ),
              ),
              Text(
                item.subtotal.toCOP,
                style: AppDesignTextStyles.boldInter16(
                  AppDesignColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
