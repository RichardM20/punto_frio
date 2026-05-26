import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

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
            ? const BorderSide(color: Colors.red, width: 2)
            : BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = _CardContent(product: product);

          if (expandInGridCell) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                14, needsRestock ? 18 : 14, 14, 14,
              ),
              child: content,
            );
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
              14, needsRestock ? 18 : 14, 14, 14,
            ),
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
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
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
}

class _CardContent extends StatelessWidget {
  const _CardContent({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = _buildPresentationRows(product);
    final mode = product.pricingUiMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ProductHeader(product: product),
        const SizedBox(height: 10),
        _StockRow(product: product),
        const SizedBox(height: 12),
        Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
        const SizedBox(height: 12),
        _PriceSection(
          rows: rows,
          mode: mode,
          theme: theme,
        ),
      ],
    );
  }
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = product.imageUrl != null &&
        product.imageUrl!.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        _ProductIcon(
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
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _stockTotalLabel(product),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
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

class _ProductIcon extends StatelessWidget {
  const _ProductIcon({this.imageUrl, required this.categoryId});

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
        color: AppDesignTokens.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        _categoryIcon(categoryId),
        color: Colors.amber.shade700,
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

class _StockRow extends StatelessWidget {
  const _StockRow({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final presentations = product.salePresentations;
    if (presentations.length <= 3) {
      return Row(
        spacing: 6,
        children: presentations.map((p) {
          final suffix = conversionSuffixForBaseUnit(product.baseUnitType);
          return Expanded(
            child: _StockChip(
              label: p.name,
              suffix: '${p.conversionFactor} $suffix',
            ),
          );
        }).toList(),
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: presentations.map((p) {
        final suffix = conversionSuffixForBaseUnit(product.baseUnitType);
        return _StockChip(
          label: p.name,
          suffix: '${p.conversionFactor} $suffix',
        );
      }).toList(),
    );
  }
}

class _StockChip extends StatelessWidget {
  const _StockChip({required this.label, this.suffix});

  final String label;
  final String? suffix;

  @override
  Widget build(BuildContext context) {

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.blueGrey.shade800,
                ),
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  suffix!,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: Colors.blueGrey.shade500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Fila unificada para la tabla de precios (configurable o legacy).
class _PresentationPriceRow {
  const _PresentationPriceRow({
    required this.name,
    this.priceSingle = 0,
    this.priceAmbient = 0,
    this.priceCold = 0,
  });

  final String name;
  final int priceSingle;
  final int priceAmbient;
  final int priceCold;
}

List<_PresentationPriceRow> _buildPresentationRows(ProductModel product) {
  return product.salePresentations.map((p) {
    return _PresentationPriceRow(
      name: p.name,
      priceSingle: p.priceSingleCop,
      priceAmbient: p.priceAmbientCop,
      priceCold: p.priceColdCop,
    );
  }).toList();
}

class _PriceSection extends StatelessWidget {
  const _PriceSection({
    required this.rows,
    required this.mode,
    required this.theme,
  });

  final List<_PresentationPriceRow> rows;
  final ProductPricingUiMode mode;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final headerStyle = TextStyle(
      fontSize: 10.5,
      fontWeight: FontWeight.w700,
      color: Colors.blueGrey.shade700,
    );
    final labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Colors.blueGrey.shade800,
    );
    final borderColor = Colors.grey.shade200;

    final showAmbient = mode == ProductPricingUiMode.dual ||
        mode == ProductPricingUiMode.ambientOnly;
    final showCold = mode == ProductPricingUiMode.dual ||
        mode == ProductPricingUiMode.coldOnly;
    final showSingle = mode == ProductPricingUiMode.single;

    final columnCount = 1 +
        (showAmbient ? 1 : 0) +
        (showCold ? 1 : 0) +
        (showSingle ? 1 : 0);

    if (columnCount <= 1 && !showSingle) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Precios (COP)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Table(
          columnWidths: _columnWidths(columnCount),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            _headerRow(
              headerStyle: headerStyle,
              showAmbient: showAmbient,
              showCold: showCold,
              showSingle: showSingle,
            ),
            ...rows.map((row) => _priceRow(
                  row: row,
                  labelStyle: labelStyle,
                  borderColor: borderColor,
                  showAmbient: showAmbient,
                  showCold: showCold,
                  showSingle: showSingle,
                )),
          ],
        ),
      ],
    );
  }

  Map<int, TableColumnWidth> _columnWidths(int totalCols) {
    if (totalCols == 2) {
      return const {
        0: FlexColumnWidth(1.2),
        1: FlexColumnWidth(1),
      };
    }
    return const {
      0: FlexColumnWidth(1),
      1: FlexColumnWidth(1.35),
      2: FlexColumnWidth(1.35),
    };
  }

  TableRow _headerRow({
    required TextStyle headerStyle,
    required bool showAmbient,
    required bool showCold,
    required bool showSingle,
  }) {
    return TableRow(
      children: [
        const SizedBox(height: 22),
        if (showSingle)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Precio',
              textAlign: TextAlign.center,
              style: headerStyle,
            ),
          ),
        if (showAmbient)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Caliente',
              textAlign: TextAlign.center,
              style: headerStyle,
            ),
          ),
        if (showCold)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Fría',
              textAlign: TextAlign.center,
              style: headerStyle,
            ),
          ),
      ],
    );
  }

  TableRow _priceRow({
    required _PresentationPriceRow row,
    required TextStyle labelStyle,
    required Color borderColor,
    required bool showAmbient,
    required bool showCold,
    required bool showSingle,
  }) {
    return TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: borderColor, width: 0.5),
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(row.name, style: labelStyle),
        ),
        if (showSingle) _PriceCell(cop: row.priceSingle),
        if (showAmbient) _PriceCell(cop: row.priceAmbient),
        if (showCold) _PriceCell(cop: row.priceCold),
      ],
    );
  }
}

class _PriceCell extends StatelessWidget {
  const _PriceCell({required this.cop});

  final int cop;

  @override
  Widget build(BuildContext context) {
    final text = cop <= 0 ? '—' : cop.toCOP;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: cop <= 0 ? Colors.blueGrey.shade400 : Colors.green,
            ),
          ),
        ),
      ),
    );
  }
}
