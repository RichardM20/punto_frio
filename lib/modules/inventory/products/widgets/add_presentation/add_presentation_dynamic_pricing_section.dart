import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/product.dart';
import 'package:get/get.dart';

/// Bloque **PRECIO DINÁMICO**: tarjetas de precio COP por canal según toggles del producto.
class AddPresentationDynamicPricingSection
    extends GetView<ProductConfigureController> {
  const AddPresentationDynamicPricingSection({
    super.key,
    required this.priceColdController,
    required this.priceAmbientController,
    required this.priceSingleController,
    required this.costPresentationCop,
    this.onPriceChanged,
  });

  /// Input precio fría.
  final TextEditingController priceColdController;

  /// Input precio clima.
  final TextEditingController priceAmbientController;

  /// Input precio único.
  final TextEditingController priceSingleController;

  /// Costo por presentación (costo base × factor) para margen estimado.
  final int costPresentationCop;

  /// Al editar precio manual en [AddPresentationPricingCard].
  final VoidCallback? onPriceChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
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
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.onSurfaceMuted,
                ).copyWith(letterSpacing: 0.6),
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
              costPresentationCop: costPresentationCop,
              onPriceChanged: onPriceChanged,
            ),
          if (controller.showPrecioFrio) ...[
            AddPresentationPricingCard(
              title: 'PRECIO VENTA FRÍA',
              trailingIcon: Icons.ac_unit,
              trailingIconColor: AppDesignColors.variationColdIcon,
              trailingIconBg: AppDesignColors.variationColdSurface,
              priceController: priceColdController,
              costPresentationCop: costPresentationCop,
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
              costPresentationCop: costPresentationCop,
              onPriceChanged: onPriceChanged,
            ),
        ],
      ),
    );
  }
}
