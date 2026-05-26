import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Cabecera de tarjeta de producto: icono/imagen + nombre + total stock.
class CardProductHeader extends StatelessWidget {
  const CardProductHeader({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        product.imageUrl != null && product.imageUrl!.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        CardProductIcon(
          imageUrl: hasImage ? product.imageUrl : null,
          categoryId: product.categoryId,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                product.name,
                style: AppDesignTextStyles.boldInter16(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _stockTotalLabel(product),
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _stockTotalLabel(ProductModel p) {
    final suffix = conversionSuffixForBaseUnit(p.baseUnitType);
    return 'Total: ${p.stockUnits} $suffix.';
  }
}

/// Icono del producto: muestra imagen de red o placeholder por categoría.
class CardProductIcon extends StatelessWidget {
  const CardProductIcon({super.key, this.imageUrl, required this.categoryId});

  final String? imageUrl;
  final String categoryId;

  @override
  Widget build(BuildContext context) {
    const size = 40.0;

    if (imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _iconPlaceholder(size),
        ),
      );
    }
    return _iconPlaceholder(size);
  }

  Widget _iconPlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppDesignColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        _categoryIcon(categoryId),
        color: AppDesignColors.primary,
        size: 24,
      ),
    );
  }

  static IconData _categoryIcon(String categoryId) {
    switch (categoryId) {
      case 'cervezas':
        return Icons.sports_bar_outlined;
      case 'gaseosas_jugos':
        return Icons.local_drink_outlined;
      case 'licores':
        return Icons.wine_bar_outlined;
      case 'comidas_rapidas':
        return Icons.fastfood_outlined;
      case 'snacks':
        return Icons.cookie_outlined;
      case 'lacteos':
        return Icons.water_drop_outlined;
      case 'abarrotes':
        return Icons.inventory_2_outlined;
      case 'congelados':
        return Icons.ac_unit_outlined;
      case 'cigarrillos_tabaco':
        return Icons.smoking_rooms_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }
}
