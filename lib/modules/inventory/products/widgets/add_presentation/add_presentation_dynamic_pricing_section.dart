import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/product.dart';
import 'package:get/get.dart';

/// Bloque **PRECIO DINÁMICO**: tarjetas de precio COP por canal según toggles del producto.
///
/// [onPriceChanged] debe sincronizar margen % (p. ej. [marginPercentsFromSalePrices] en el sheet).
class AddPresentationDynamicPricingSection
    extends GetView<ProductConfigureController> {
  const AddPresentationDynamicPricingSection({
    super.key,
    required this.priceColdController,
    required this.priceAmbientController,
    required this.priceSingleController,
    required this.marginEstColdLabel,
    required this.marginEstAmbientLabel,
    required this.marginEstSingleLabel,
    this.onPriceChanged,
  });

  /// Input precio fría.
  final TextEditingController priceColdController;

  /// Input precio clima.
  final TextEditingController priceAmbientController;

  /// Input precio único.
  final TextEditingController priceSingleController;

  /// «MARGEN EST.» canal frío (texto ya formateado, p. ej. `23%`).
  final String marginEstColdLabel;

  /// «MARGEN EST.» canal clima.
  final String marginEstAmbientLabel;

  /// «MARGEN EST.» precio único.
  final String marginEstSingleLabel;

  /// Al editar precio manual en [AddPresentationPricingCard].
  final VoidCallback? onPriceChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(
                Icons.payments_outlined,
                size: 18,
                color: AppDesignColors.primary,
              ),
              Text(
                'PRECIO DINÁMICO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          if (controller.showPrecioClima)
            AddPresentationPricingCard(
              title: 'PRECIO VENTA AL CLIMA',
              trailingIcon: Icons.wb_sunny_outlined,
              trailingIconColor: AppDesignColors.variationAmbientIcon,
              trailingIconBg: AppDesignColors.variationAmbientSurface,
              priceController: priceAmbientController,
              estimatedMarginLabel: marginEstAmbientLabel,
              onPriceChanged: onPriceChanged,
            ),
          if (controller.showPrecioFrio) ...[
            AddPresentationPricingCard(
              title: 'PRECIO VENTA FRÍA',
              trailingIcon: Icons.ac_unit,
              trailingIconColor: AppDesignColors.variationColdIcon,
              trailingIconBg: AppDesignColors.variationColdSurface,
              priceController: priceColdController,
              estimatedMarginLabel: marginEstColdLabel,
              onPriceChanged: onPriceChanged,
            ),
          ],

          if (controller.showPrecioUnico)
            AddPresentationPricingCard(
              title: 'PRECIO VENTA',
              trailingIcon: Icons.sell_outlined,
              trailingIconColor: AppDesignColors.primary,
              trailingIconBg: AppDesignColors.variationColdSurface,
              priceController: priceSingleController,
              estimatedMarginLabel: marginEstSingleLabel,
              onPriceChanged: onPriceChanged,
            ),
        ],
      ),
    );
  }
}
