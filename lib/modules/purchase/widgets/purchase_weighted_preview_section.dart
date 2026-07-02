import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

import '../controllers/purchase_controller.dart';

/// Tendencia agregada de precios de presentaciones (vista previa).
enum _PricesTrendKind { up, down, mixed, same, notApplicable }

class _PurchaseWeightedPreviewTrend {
  _PurchaseWeightedPreviewTrend._();

  static ({int up, int down, int same}) _countPriceDeltas(
    PurchaseWeightedPreviewRow row,
  ) {
    final newP = row.newPresentations;
    if (newP == null) return (up: 0, down: 0, same: 0);
    var up = 0;
    var down = 0;
    var same = 0;

    final prevById = {for (final p in row.previousPresentations) p.id: p};

    for (final np in newP) {
      final pp = prevById[np.id];
      if (pp == null) continue;
      for (final delta in _channelDeltas(pp, np, row.pricingUiMode)) {
        if (delta > 0) {
          up++;
        } else if (delta < 0) {
          down++;
        } else {
          same++;
        }
      }
    }
    return (up: up, down: down, same: same);
  }

  /// Devuelve las diferencias de precio por canal activo para un par prev/new.
  static List<int> _channelDeltas(
    SalePresentationModel prev,
    SalePresentationModel next,
    ProductPricingUiMode mode,
  ) {
    switch (mode) {
      case ProductPricingUiMode.single:
        return [next.priceSingleCop - prev.priceSingleCop];
      case ProductPricingUiMode.coldOnly:
        return [next.priceColdCop - prev.priceColdCop];
      case ProductPricingUiMode.ambientOnly:
        return [next.priceAmbientCop - prev.priceAmbientCop];
      case ProductPricingUiMode.dual:
        return [
          next.priceColdCop - prev.priceColdCop,
          next.priceAmbientCop - prev.priceAmbientCop,
        ];
    }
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

  /// Etiqueta corta para chip de **costo**.
  static ({String label, Color fg, Color bg}) costChipStyle(
    PurchaseWeightedPreviewRow row,
  ) {
    if (row.retailEffect == PurchaseWeightedPreviewRetailEffect.noCostChange) {
      return (
        label: 'Costo igual',
        fg: AppDesignColors.onSurfaceStrong,
        bg: AppDesignColors.onSurfaceVariantLight,
      );
    }
    final cmp = row.newCostReferenceCop.compareTo(row.previousCostReferenceCop);
    if (cmp > 0) {
      return (
        label: 'Costo sube',
        fg: AppDesignColors.onSuccessStrong,
        bg: AppDesignColors.success,
      );
    }
    if (cmp < 0) {
      return (
        label: 'Costo baja',
        fg: AppDesignColors.error,
        bg: AppDesignColors.error,
      );
    }
    return (
      label: 'Costo igual',
      fg: AppDesignColors.onSurfaceStrong,
      bg: AppDesignColors.onSurfaceVariantLight,
    );
  }

  /// Etiqueta corta para chip de **precios de venta** (agregado N celdas o N/A).
  static ({String label, Color fg, Color bg})? pricesChipStyle(
    PurchaseWeightedPreviewRow row,
  ) {
    switch (row.retailEffect) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return null;
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return (
          label: 'Precios sin cambio',
          fg: AppDesignColors.onSurfaceStrong,
          bg: AppDesignColors.onSurfaceVariantLight,
        );
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        switch (pricesTrendKind(row)) {
          case _PricesTrendKind.up:
            return (
              label: 'Precios suben',
              fg: AppDesignColors.onSuccessStrong,
              bg: AppDesignColors.success,
            );
          case _PricesTrendKind.down:
            return (
              label: 'Precios bajan',
              fg: AppDesignColors.error,
              bg: AppDesignColors.error,
            );
          case _PricesTrendKind.mixed:
            return (
              label: 'Precios suben y bajan',
              fg: AppDesignColors.onWarning,
              bg: AppDesignColors.warning,
            );
          case _PricesTrendKind.same:
            return (
              label: 'Precios igual',
              fg: AppDesignColors.onSurfaceStrong,
              bg: AppDesignColors.onSurfaceVariantLight,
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
        style: AppDesignTextStyles.semiboldInter11(foreground).copyWith(
          fontSize: 10,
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

  static String _effectLabel(PurchaseWeightedPreviewRow row) {
    switch (row.retailEffect) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return 'Sin cambio de costo';
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return 'Costo se actualiza; precios de venta no';
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        return 'El costo y los precios de venta se actualizarán automáticamente.';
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
      return 'Ningún cambio de costo esperado con los datos actuales.';
    }
    if (prices == 0) {
      return '$cost producto(s) con nuevo costo · precios de venta sin cambio.';
    }
    return '$cost producto(s) con nuevo costo · $prices con precios recalculados.';
  }

  static String _productSubtitle(PurchaseWeightedPreviewRow row) {
    switch (row.retailEffect) {
      case PurchaseWeightedPreviewRetailEffect.noCostChange:
        return 'Sin cambio de costo';
      case PurchaseWeightedPreviewRetailEffect.costOnly:
        return '${row.previousCostReferenceCop.toCOP} → ${row.newCostReferenceCop.toCOP} · precios sin cambio';
      case PurchaseWeightedPreviewRetailEffect.pricesRecalculated:
        return '${row.previousCostReferenceCop.toCOP} → ${row.newCostReferenceCop.toCOP} · se actualizan precios';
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
      color: AppDesignColors.primaryExtraLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppDesignColors.primaryLight),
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
                      color: AppDesignColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Costo y precios al confirmar',
                            style: AppDesignTextStyles.semiboldInter15(
                              AppDesignColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _globalSubtitle(rows),
                            style: AppDesignTextStyles.regularInter12(
                              AppDesignColors.onSurfaceStrong,
                            ).copyWith(height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (changed.isEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'No hay productos con cambio de costo en esta compra.',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceMuted,
                    ).copyWith(fontStyle: FontStyle.italic),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  Text(
                    'Por producto: activa o desactiva si los precios de venta siguen el nuevo '
                    'costo (solo si el cambio de costo es al menos '
                    '${kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices.toCOP}).',
                    style: AppDesignTextStyles.regularInter11(
                      AppDesignColors.onSurfaceStrong,
                    ).copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Toca el nombre o la flecha para ver el detalle:',
                    style: AppDesignTextStyles.semiboldInter12(
                      AppDesignColors.primaryDark,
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
                  side: BorderSide(color: AppDesignColors.primaryLight),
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
                                        style: AppDesignTextStyles.semiboldInter15(
                                          AppDesignColors.onSurface,
                                        ),
                                      ),
                                      Text(
                                        _productSubtitle(r),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppDesignTextStyles.regularInter11(
                                          AppDesignColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _PurchasePreviewTrendTags(row: r),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: AppDesignColors.primaryLight,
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '$unchangedCount producto(s) en el carrito sin cambio de costo.',
                style: AppDesignTextStyles.regularInter11(
                  AppDesignColors.onSurfaceMuted,
                ),
              ),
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
  final showsPriceTable =
      row.retailEffect ==
          PurchaseWeightedPreviewRetailEffect.pricesRecalculated &&
      row.newPresentations != null &&
      row.newPresentations!.isNotEmpty;

  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final maxH = MediaQuery.sizeOf(ctx).height * 0.92;

      Widget header() {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 4),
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
                      style: AppDesignTextStyles.extraBoldInter18().copyWith(
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PurchasePreviewTrendTags(row: row),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 22),
                onPressed: () => Navigator.of(ctx).pop(),
                tooltip: 'Cerrar',
              ),
            ],
          ),
        );
      }

      final body = _PurchaseWeightedPreviewProductDetailBody(row: row);

      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 440,
            maxHeight: showsPriceTable ? maxH * 0.85 : maxH,
          ),
          child: showsPriceTable
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header(),
                    const SizedBox(height: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
  const _PurchaseWeightedPreviewProductDetailBody({required this.row});

  final PurchaseWeightedPreviewRow row;

  static Color _deltaColor(int previous, int next) {
    if (next > previous) return AppDesignColors.onSuccess;
    if (next < previous) return AppDesignColors.error;
    return AppDesignColors.onSurfaceStrong;
  }

  static IconData _deltaIcon(int previous, int next) {
    if (next > previous) return Icons.north_east;
    if (next < previous) return Icons.south_west;
    return Icons.horizontal_rule;
  }

  static String _percentChange(int previous, int next) {
    if (previous <= 0) return '';
    final pct = ((next - previous) / previous * 100);
    final sign = pct >= 0 ? '+' : '';
    return '$sign${pct.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final hasCostChange =
        row.retailEffect != PurchaseWeightedPreviewRetailEffect.noCostChange;
    final suffix = row.stockUnitSuffix;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Stock info row ---
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppDesignColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: AppDesignColors.onSurfaceMuted,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Stock actual: ${row.stockUnitsBefore} $suffix',
                    style: AppDesignTextStyles.regularInter13(
                      AppDesignColors.onSurfaceStrong,
                    ),
                  ),
                ],
              ),
              Text(
                '+ ${row.purchaseTotalUnits} $suffix entrantes',
                style: AppDesignTextStyles.semiboldInter13(
                  AppDesignColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // --- Cost change card ---
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppDesignColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppDesignColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'CAMBIO DE COSTO',
                    style: AppDesignTextStyles.semiboldInter11(
                      AppDesignColors.onSurfaceMuted,
                    ).copyWith(letterSpacing: 0.6),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppDesignColors.primaryLight),
                      color: AppDesignColors.primaryExtraLight,
                    ),
                    child: Text(
                      row.costReferenceLabel,
                      style: AppDesignTextStyles.semiboldInter11(
                        AppDesignColors.primary,
                      ).copyWith(
                        fontSize: 10,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (hasCostChange) ...[
                Text(
                  row.previousCostReferenceCop.toCOP,
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.hint,
                  ).copyWith(decoration: TextDecoration.lineThrough),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      row.newCostReferenceCop.toCOP,
                      style: AppDesignTextStyles.extraBoldManrope26(
                        AppDesignColors.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _deltaIcon(
                        row.previousCostReferenceCop,
                        row.newCostReferenceCop,
                      ),
                      size: 20,
                      color: _deltaColor(
                        row.previousCostReferenceCop,
                        row.newCostReferenceCop,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _percentChange(
                        row.previousCostReferenceCop,
                        row.newCostReferenceCop,
                      ),
                      style: AppDesignTextStyles.semiboldInter14(
                        _deltaColor(
                          row.previousCostReferenceCop,
                          row.newCostReferenceCop,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                Text(
                  '${row.previousCostReferenceCop.toCOP} (sin cambio)',
                  style: AppDesignTextStyles.boldInter18(
                    AppDesignColors.onSurfaceMuted,
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                PurchaseWeightedPreviewSection._effectLabel(row),
                style: AppDesignTextStyles.regularInter12(
                  row.retailEffect ==
                          PurchaseWeightedPreviewRetailEffect
                              .pricesRecalculated
                      ? AppDesignColors.primary
                      : AppDesignColors.onSurfaceMuted,
                ).copyWith(
                  fontStyle:
                      row.retailEffect ==
                          PurchaseWeightedPreviewRetailEffect
                              .pricesRecalculated
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
              ),
            ],
          ),
        ),

        // --- Price table ---
        if (row.retailEffect ==
                PurchaseWeightedPreviewRetailEffect.pricesRecalculated &&
            row.newPresentations != null &&
            row.newPresentations!.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Precios de venta sugeridos',
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                'NUEVOS VS ACTUALES',
                style: AppDesignTextStyles.semiboldInter11(
                  AppDesignColors.hint,
                ).copyWith(
                  fontSize: 9,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _suggestedPricesTable(row),
        ],
      ],
    );
  }

  static Widget _suggestedPricesTable(PurchaseWeightedPreviewRow row) {
    final newP = row.newPresentations!;
    final prevById = {for (final p in row.previousPresentations) p.id: p};
    final mode = row.pricingUiMode;
    final isDual = mode == ProductPricingUiMode.dual;
    final channels = _activeChannels(mode);

    final headerStyle = AppDesignTextStyles.regularInter10(
      AppDesignColors.hint,
    ).copyWith(letterSpacing: 0.4);

    return Column(
      children: [
        // Header row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  isDual ? 'PRESENTACIÓN / CANAL' : 'PRESENTACIÓN',
                  style: headerStyle,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'ACTUAL',
                  style: headerStyle,
                  textAlign: TextAlign.right,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'NUEVO',
                  style: headerStyle,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Divider(height: 1, color: AppDesignColors.divider),
        // Data rows
        ...newP.expand((np) {
          final pp = prevById[np.id];
          return channels.asMap().entries.map((entry) {
            final ci = entry.key;
            final ch = entry.value;
            final prev = pp != null ? _priceForChannel(pp, ch) : 0;
            final neu = _priceForChannel(np, ch);
            return _PriceTableRow(
              presentationName: np.name,
              channelLabel: isDual ? ch.label : null,
              showName: !isDual || ci == 0,
              previousPrice: prev,
              newPrice: neu,
            );
          });
        }),
      ],
    );
  }

  static List<_PriceChannel> _activeChannels(ProductPricingUiMode mode) {
    switch (mode) {
      case ProductPricingUiMode.single:
        return [_PriceChannel.single];
      case ProductPricingUiMode.coldOnly:
        return [_PriceChannel.cold];
      case ProductPricingUiMode.ambientOnly:
        return [_PriceChannel.ambient];
      case ProductPricingUiMode.dual:
        return [_PriceChannel.cold, _PriceChannel.ambient];
    }
  }

  static int _priceForChannel(SalePresentationModel p, _PriceChannel ch) {
    switch (ch) {
      case _PriceChannel.single:
        return p.priceSingleCop;
      case _PriceChannel.cold:
        return p.priceColdCop;
      case _PriceChannel.ambient:
        return p.priceAmbientCop;
    }
  }
}

class _PriceTableRow extends StatelessWidget {
  const _PriceTableRow({
    required this.presentationName,
    this.channelLabel,
    required this.showName,
    required this.previousPrice,
    required this.newPrice,
  });

  final String presentationName;
  final String? channelLabel;
  final bool showName;
  final int previousPrice;
  final int newPrice;

  @override
  Widget build(BuildContext context) {
    final deltaColor = _PurchaseWeightedPreviewProductDetailBody._deltaColor(
      previousPrice,
      newPrice,
    );

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppDesignColors.borderSubtle)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showName)
                  Text(
                    presentationName,
                    style: AppDesignTextStyles.semiboldInter14(),
                  ),
                if (channelLabel != null)
                  Text(
                    channelLabel!,
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              previousPrice.toCOP,
              textAlign: TextAlign.right,
              style: AppDesignTextStyles.regularInter13(
                AppDesignColors.onSurfaceMuted,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  _PurchaseWeightedPreviewProductDetailBody._deltaIcon(
                    previousPrice,
                    newPrice,
                  ),
                  size: 14,
                  color: deltaColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    newPrice.toCOP,
                    textAlign: TextAlign.right,
                    style: AppDesignTextStyles.semiboldInter13(deltaColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _PriceChannel { single, cold, ambient }

extension on _PriceChannel {
  String get label {
    switch (this) {
      case _PriceChannel.single:
        return 'Precio';
      case _PriceChannel.cold:
        return 'Fría';
      case _PriceChannel.ambient:
        return 'Caliente';
    }
  }
}
