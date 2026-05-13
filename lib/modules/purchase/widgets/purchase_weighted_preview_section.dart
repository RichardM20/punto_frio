import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../controllers/purchase_controller.dart';

/// Tendencia agregada de las 6 celdas de precios (vista previa).
enum _PricesTrendKind { up, down, mixed, same, notApplicable }

class _PurchaseWeightedPreviewTrend {
  _PurchaseWeightedPreviewTrend._();

  static ({int up, int down, int same}) _countPriceDeltas(
    PurchaseWeightedPreviewRow row,
  ) {
    final next = row.newPricesByKey;
    if (next == null) return (up: 0, down: 0, same: 0);
    var up = 0;
    var down = 0;
    var same = 0;
    for (final pres in UnitType.values) {
      for (final temp in Temperature.values) {
        final key = '${pres.value}_${temp.value}';
        final prev = row.previousPrices[key] ?? 0;
        final neu = next[key] ?? 0;
        if (neu > prev) {
          up++;
        } else if (neu < prev) {
          down++;
        } else {
          same++;
        }
      }
    }
    return (up: up, down: down, same: same);
  }

  static _PricesTrendKind pricesTrendKind(PurchaseWeightedPreviewRow row) {
    switch (row.retailEffect) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return _PricesTrendKind.notApplicable;
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return _PricesTrendKind.notApplicable;
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        final c = _countPriceDeltas(row);
        if (c.up > 0 && c.down > 0) return _PricesTrendKind.mixed;
        if (c.up > 0) return _PricesTrendKind.up;
        if (c.down > 0) return _PricesTrendKind.down;
        return _PricesTrendKind.same;
    }
  }

  /// Etiqueta corta para chip de **costo por caja**.
  static ({String label, Color fg, Color bg}) costChipStyle(
    PurchaseWeightedPreviewRow row,
  ) {
    if (row.retailEffect == PurchaseWeightedPreviewRetailEffect.noCostChange) {
      return (
        label: 'Costo: sin cambio',
        fg: Colors.grey.shade800,
        bg: Colors.grey.shade400,
      );
    }
    final cmp = row.newCostPerBoxCOP.compareTo(row.previousCostPerBoxCOP);
    if (cmp > 0) {
      return (
        label: 'Costo: sube',
        fg: Colors.green.shade900,
        bg: Colors.green.shade600,
      );
    }
    if (cmp < 0) {
      return (
        label: 'Costo: baja',
        fg: Colors.red.shade900,
        bg: Colors.red.shade600,
      );
    }
    return (
      label: 'Costo: igual',
      fg: Colors.blueGrey.shade800,
      bg: Colors.blueGrey.shade400,
    );
  }

  /// Etiqueta corta para chip de **precios de venta** (agregado 6 celdas o N/A).
  static ({String label, Color fg, Color bg})? pricesChipStyle(
    PurchaseWeightedPreviewRow row,
  ) {
    switch (row.retailEffect) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return null;
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return (
          label: 'Precios: sin cambio',
          fg: Colors.blueGrey.shade800,
          bg: Colors.blueGrey.shade500,
        );
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        switch (pricesTrendKind(row)) {
          case _PricesTrendKind.up:
            return (
              label: 'Precios: suben',
              fg: Colors.green.shade900,
              bg: Colors.green.shade600,
            );
          case _PricesTrendKind.down:
            return (
              label: 'Precios: bajan',
              fg: Colors.red.shade900,
              bg: Colors.red.shade600,
            );
          case _PricesTrendKind.mixed:
            return (
              label: 'Precios: suben y bajan',
              fg: Colors.deepOrange.shade900,
              bg: Colors.deepOrange.shade600,
            );
          case _PricesTrendKind.same:
            return (
              label: 'Precios: igual',
              fg: Colors.blueGrey.shade800,
              bg: Colors.blueGrey.shade400,
            );
          case _PricesTrendKind.notApplicable:
            return null;
        }
    }
  }
}

class _PurchasePreviewTrendTags extends StatelessWidget {
  const _PurchasePreviewTrendTags({required this.row});

  final PurchaseWeightedPreviewRow row;

  @override
  Widget build(BuildContext context) {
    final cost = _PurchaseWeightedPreviewTrend.costChipStyle(row);
    final price = _PurchaseWeightedPreviewTrend.pricesChipStyle(row);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        _TrendTag(label: cost.label, foreground: cost.fg, accent: cost.bg),
        if (price != null)
          _TrendTag(label: price.label, foreground: price.fg, accent: price.bg),
      ],
    );
  }
}

class _TrendTag extends StatelessWidget {
  const _TrendTag({
    required this.label,
    required this.foreground,
    required this.accent,
  });

  final String label;
  final Color foreground;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: foreground,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Resumen compacto en el sheet de compra: qué productos cambiarían costo/precios.
/// El detalle (tabla de precios, etc.) se abre en [showPurchaseWeightedPreviewProductDialog].
///
/// Cada fila con cambio de costo incluye un switch (vía [PurchaseController]) para decidir
/// si los precios de venta siguen el nuevo costo en ese producto.
class PurchaseWeightedPreviewSection extends StatelessWidget {
  const PurchaseWeightedPreviewSection({super.key, required this.rows});

  final List<PurchaseWeightedPreviewRow> rows;

  static String _effectLabel(PurchaseWeightedPreviewRetailEffect e) {
    switch (e) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return 'Sin cambio de costo por caja';
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return 'Costo por caja se actualiza; precios de venta no';
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        return 'Costo y precios de venta se actualizarán';
    }
  }

  static String _globalSubtitle(List<PurchaseWeightedPreviewRow> rows) {
    final cost = rows
        .where(
          (r) =>
              r.retailEffect !=
              PurchaseWeightedPreviewRetailEffect.noCostChange,
        )
        .length;
    final prices = rows
        .where(
          (r) =>
              r.retailEffect ==
              PurchaseWeightedPreviewRetailEffect.pricesRecalculated,
        )
        .length;
    if (cost == 0) {
      return 'Ningún cambio de costo por caja esperado con los datos actuales.';
    }
    if (prices == 0) {
      return '$cost producto(s) con nuevo costo; precios de venta sin cambio (umbral o desactivado por producto).';
    }
    return '$cost producto(s) con nuevo costo · $prices con precios recalculados.';
  }

  static String _productSubtitle(PurchaseWeightedPreviewRow row) {
    switch (row.retailEffect) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return 'Sin cambio de costo por caja';
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return '${row.previousCostPerBoxCOP.toCOP} → ${row.newCostPerBoxCOP.toCOP} · precios sin cambio';
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        return '${row.previousCostPerBoxCOP.toCOP} → ${row.newCostPerBoxCOP.toCOP} · se actualizan precios';
    }
  }

  @override
  Widget build(BuildContext context) {
    final changed = rows
        .where(
          (r) =>
              r.retailEffect !=
              PurchaseWeightedPreviewRetailEffect.noCostChange,
        )
        .toList();
    final unchangedCount = rows.length - changed.length;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.indigo.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.indigo.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.price_change_outlined,
                      size: 22,
                      color: Colors.indigo.shade800,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Costo y precios al confirmar',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.indigo.shade900,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _globalSubtitle(rows),
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (changed.isEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'No hay productos con cambio de costo por caja en esta compra.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  Text(
                    'Por producto: activa o desactiva si los precios de venta siguen el nuevo '
                    'costo (solo si el cambio de costo por caja es al menos '
                    '${kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices.toCOP}).',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Toca el nombre o la flecha para ver el detalle:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo.shade900,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ],
            ),
          ),
          if (changed.isNotEmpty) ...[
            ...changed.map(
              (r) => Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.indigo.shade100),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => showPurchaseWeightedPreviewProductDialog(
                            context,
                            r,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 2,
                              horizontal: 2,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    spacing: 2,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.productName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        _productSubtitle(r),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.indigo.shade800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _PurchasePreviewTrendTags(row: r),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: Colors.indigo.shade400,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Obx(() {
                        final purchaseController = PurchaseController.to;
                        return Tooltip(
                          message:
                              'Actualizar precios de venta con el nuevo costo',
                          child: Switch.adaptive(
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            value:
                                purchaseController
                                    .applyWeightedRetailPricesByProductId[r
                                    .productId] ??
                                true,
                            onChanged: (v) => purchaseController
                                .setApplyWeightedRetailPricesForProduct(
                                  r.productId,
                                  v,
                                ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (unchangedCount > 0) ...[
            const SizedBox(height: 8),
            Text(
              '$unchangedCount producto(s) en el carrito sin cambio de costo por caja.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
            ),
          ],
        ],
      ),
    );
  }
}

/// Abre el detalle de vista previa (costo, efecto y tabla de precios) para un producto.
Future<void> showPurchaseWeightedPreviewProductDialog(
  BuildContext context,
  PurchaseWeightedPreviewRow row,
) {
  final theme = Theme.of(context);
  final showsPriceTable =
      row.retailEffect ==
          PurchaseWeightedPreviewRetailEffect.pricesRecalculated &&
      row.newPricesByKey != null;

  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final maxH = MediaQuery.sizeOf(ctx).height * 0.92;

      Widget header() {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      row.productName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _PurchasePreviewTrendTags(row: row),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(ctx).pop(),
                tooltip: 'Cerrar',
              ),
            ],
          ),
        );
      }

      final body = _PurchaseWeightedPreviewProductDetailBody(
        row: row,
        showTrendTagsInBody: showsPriceTable,
      );

      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 440,
            maxHeight: showsPriceTable ? 620 : maxH,
          ),
          child: showsPriceTable
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header(),
                    Divider(height: 1, color: Colors.grey.shade300),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                        child: body,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header(),
                    Divider(height: 1, color: Colors.grey.shade300),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                      child: body,
                    ),
                  ],
                ),
        ),
      );
    },
  );
}

class _PurchaseWeightedPreviewProductDetailBody extends StatelessWidget {
  const _PurchaseWeightedPreviewProductDetailBody({
    required this.row,
    this.showTrendTagsInBody = true,
  });

  final PurchaseWeightedPreviewRow row;

  /// En el modal, las etiquetas van en el encabezado si no hay tabla; si hay tabla,
  /// se repiten en el cuerpo para quien hace scroll.
  final bool showTrendTagsInBody;

  static Color _deltaColor(int previous, int next) {
    if (next > previous) return Colors.green.shade800;
    if (next < previous) return Colors.red.shade800;
    return Colors.grey.shade800;
  }

  static IconData _deltaIcon(int previous, int next) {
    if (next > previous) return Icons.trending_up;
    if (next < previous) return Icons.trending_down;
    return Icons.horizontal_rule;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasCostChange =
        row.retailEffect != PurchaseWeightedPreviewRetailEffect.noCostChange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stock actual: ${row.stockUnitsBefore} u. · Ingresan en esta compra: ${row.purchaseTotalUnits} u.',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
        ),
        if (showTrendTagsInBody) ...[
          const SizedBox(height: 10),
          _PurchasePreviewTrendTags(row: row),
          const SizedBox(height: 12),
        ] else
          const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              _deltaIcon(row.previousCostPerBoxCOP, row.newCostPerBoxCOP),
              size: 22,
              color: hasCostChange
                  ? _deltaColor(row.previousCostPerBoxCOP, row.newCostPerBoxCOP)
                  : Colors.grey.shade600,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasCostChange
                    ? 'Costo por caja: ${row.previousCostPerBoxCOP.toCOP} → ${row.newCostPerBoxCOP.toCOP}'
                    : 'Costo por caja: ${row.previousCostPerBoxCOP.toCOP} (sin cambio)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: hasCostChange
                      ? _deltaColor(
                          row.previousCostPerBoxCOP,
                          row.newCostPerBoxCOP,
                        )
                      : Colors.indigo.shade900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          PurchaseWeightedPreviewSection._effectLabel(row.retailEffect),
          style: TextStyle(
            fontSize: 13,
            color:
                row.retailEffect ==
                    PurchaseWeightedPreviewRetailEffect.pricesRecalculated
                ? Colors.green.shade800
                : Colors.grey.shade800,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (row.retailEffect ==
                PurchaseWeightedPreviewRetailEffect.pricesRecalculated &&
            row.newPricesByKey != null) ...[
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Text(
            'Precios de venta sugeridos',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade900,
            ),
          ),
          const SizedBox(height: 10),
          _suggestedPricesTable(row, theme),
          const SizedBox(height: 8),
          Text(
            '«Actual» = precio guardado hoy. «Nuevo» = sugerido al confirmar esta compra.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ],
      ],
    );
  }

  static const EdgeInsets _tableCellPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 10,
  );

  static Widget _suggestedPricesTable(
    PurchaseWeightedPreviewRow row,
    ThemeData theme,
  ) {
    final next = row.newPricesByKey!;
    final borderColor = Colors.grey.shade300;
    final headerStyle = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: Colors.grey.shade800,
      fontSize: 11,
    );
    final tableRows = <TableRow>[
      TableRow(
        decoration: BoxDecoration(color: Colors.grey.shade100),
        children: [
          _tableHeaderCell('Presentación', headerStyle),
          _tableHeaderCell('Actual', headerStyle),
          _tableHeaderCell('Nuevo', headerStyle),
        ],
      ),
    ];

    var i = 0;
    for (final pres in UnitType.values) {
      for (final temp in Temperature.values) {
        final key = '${pres.value}_${temp.value}';
        final prev = row.previousPrices[key] ?? 0;
        final neu = next[key] ?? 0;
        final stripe = i.isOdd ? Colors.grey.shade50 : Colors.white;
        tableRows.add(
          TableRow(
            decoration: BoxDecoration(color: stripe),
            children: [
              _presentationCell(pres, temp),
              _currentPriceCell(prev),
              _newPriceCell(prev, neu),
            ],
          ),
        );
        i++;
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Table(
        border: TableBorder(
          top: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
          left: BorderSide(color: borderColor),
          right: BorderSide(color: borderColor),
          horizontalInside: BorderSide(color: borderColor),
          verticalInside: BorderSide(color: borderColor),
        ),
        columnWidths: const {
          0: FlexColumnWidth(2.4),
          1: FlexColumnWidth(1.5),
          2: FlexColumnWidth(1.7),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: tableRows,
      ),
    );
  }

  static Widget _tableHeaderCell(String text, TextStyle? style) {
    return Padding(
      padding: _tableCellPadding,
      child: Text(text, style: style),
    );
  }

  static Widget _presentationCell(UnitType pres, Temperature temp) {
    return Padding(
      padding: _tableCellPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            pres.label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            temp.label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  static Widget _currentPriceCell(int prev) {
    return Padding(
      padding: _tableCellPadding,
      child: Text(
        prev.toCOP,
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
      ),
    );
  }

  static Widget _newPriceCell(int prev, int neu) {
    final color = _deltaColor(prev, neu);
    return Padding(
      padding: _tableCellPadding,
      child: Align(
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_deltaIcon(prev, neu), size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                neu.toCOP,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
