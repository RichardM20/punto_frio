import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Tarjeta de precio de venta dentro de **PRECIO DINÁMICO** (input + margen estimado).
class AddPresentationPricingCard extends StatelessWidget {
  const AddPresentationPricingCard({
    super.key,
    required this.title,
    required this.trailingIcon,
    required this.trailingIconColor,
    required this.trailingIconBg,
    required this.priceController,
    required this.estimatedMarginLabel,
    this.onPriceChanged,
  });

  /// Título del canal (p. ej. «PRECIO VENTA FRÍA»).
  final String title;

  /// Icono decorativo del canal.
  final IconData trailingIcon;

  final Color trailingIconColor;
  final Color trailingIconBg;

  /// Campo precio COP ([PriceInputField]).
  final TextEditingController priceController;

  /// Texto bajo «MARGEN EST.» (calculado en el sheet padre).
  final String estimatedMarginLabel;

  /// Dispara recálculo de margen % en el sheet al cambiar el precio.
  final VoidCallback? onPriceChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppDesignTextStyles.semiboldInter11(
                    AppDesignColors.onSurfaceMuted,
                  ).copyWith(letterSpacing: 0.5),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: trailingIconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(trailingIcon, size: 18, color: trailingIconColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          PriceInputField(
            controller: priceController,
            showCurrencyPrefix: true,
            hintText: '0',
            onChanged: (_) => onPriceChanged?.call(),
            validator: (_) => null,
          ),
          const SizedBox(height: 10),
          Divider(color: AppDesignColors.divider, height: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MARGEN EST.',
                style: AppDesignTextStyles.semiboldInter11(AppDesignColors.hint),
              ),
              Text(
                estimatedMarginLabel,
                style: AppDesignTextStyles.boldInter13(AppDesignColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
