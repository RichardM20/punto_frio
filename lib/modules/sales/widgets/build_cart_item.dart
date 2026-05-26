import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/sales/sales.dart';

/// Fila del carrito en el resumen de venta: cantidad editable y subtotal.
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
      margin: EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              spacing: 3,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppDesignColors.onSurface,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  cartLineSubtitle(item),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (unitHint.isNotEmpty) ...[
                  Text(
                    unitHint,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            spacing: 6,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _CartQuantityStepper(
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
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppDesignColors.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Selector [−] cantidad [+] dentro de un contenedor con borde (resumen de venta).
class _CartQuantityStepper extends StatelessWidget {
  const _CartQuantityStepper({
    required this.controller,
    required this.unitSuffix,
    required this.onDecrease,
    required this.onIncrease,
    required this.onQuantityChanged,
    required this.onEditingComplete,
  });

  final TextEditingController controller;
  final String unitSuffix;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final void Function(String value) onQuantityChanged;
  final VoidCallback onEditingComplete;

  static const double _buttonSize = 24;
  static const Color _decreaseColor = AppDesignColors.error;
  static const Color _increaseColor = AppDesignColors.success;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.outlineVariant, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          _SolidCircleIconButton(
            size: _buttonSize,
            backgroundColor: _decreaseColor,
            icon: Icons.remove,
            onPressed: onDecrease,
          ),
          CompactNumericField(
            controller: controller,
            width: 70,
            height: 35,
            textAlign: TextAlign.center,
            suffixText: unitSuffix.isEmpty ? null : unitSuffix,
            borderless: true,
            onChanged: onQuantityChanged,
            onEditingComplete: onEditingComplete,
          ),
          _SolidCircleIconButton(
            size: _buttonSize,
            backgroundColor: _increaseColor,
            icon: Icons.add,
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _SolidCircleIconButton extends StatelessWidget {
  const _SolidCircleIconButton({
    required this.size,
    required this.backgroundColor,
    required this.icon,
    required this.onPressed,
  });

  final double size;
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white, size: size * 0.55),
        ),
      ),
    );
  }
}
