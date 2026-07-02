import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_draft.dart';

/// Id de plantilla «Caja» para factor de costo referencial (unidad base `unidad`).
const String kCostReferenceTemplateCaja = 'caja';

/// Factor de conversión de la presentación sobre la que se ingresó el costo.
int costReferenceConversionFactor({
  required String baseUnitType,
  required String? costReferenceTemplateId,
  required int unitsPerBox,
  List<SalePresentationModel> salePresentations = const [],
}) {
  final tid = costReferenceTemplateId?.trim();
  if (tid == null || tid.isEmpty || tid == kCostReferenceTemplateCaja) {
    return switch (baseUnitType) {
      kBaseUnitGramos => 1000,
      kBaseUnitMililitros => 1000,
      _ => ProductModel.normalizeStoredUnitsPerBox(unitsPerBox),
    };
  }

  final known = switch (tid) {
    'unidad' => 1,
    'gramos' => 1,
    'mililitros' => 1,
    'sixpack' => 6,
    'docena' => 12,
    'kilogramos' => 1000,
    'toneladas' => 1000000,
    'litro' => 1000,
    'galon' => 3785,
    _ => null,
  };
  if (known != null) return known;

  for (final p in salePresentations) {
    if (p.id == tid) {
      return normalizedPresentationConversionFactor(p.conversionFactor);
    }
  }

  return ProductModel.normalizeStoredUnitsPerBox(unitsPerBox);
}

/// Costo de referencia en COP (presentación elegida al capturar costo).
int costReferencePresentationCop({
  required ProductModel product,
  num? costPerBaseUnitCopOverride,
}) {
  if (product.costReferenceInputCop > 0) {
    return product.costReferenceInputCop;
  }
  num base = costPerBaseUnitCopOverride ?? product.costPerBaseUnitCop;
  if (base <= 0 && product.costPerBoxCOP > 0) {
    base = costPerBaseUnitFromPresentationCost(
      costPresentationCop: product.costPerBoxCOP,
      referenceConversionFactor: product.legacyBoxConversionFactor,
    );
  }
  if (base <= 0) return 0;
  return presentationCostCop(
    costPerBaseUnitCop: base,
    conversionFactor: costReferenceConversionFactor(
      baseUnitType: product.baseUnitType,
      costReferenceTemplateId: product.costReferenceTemplateId,
      unitsPerBox: product.effectiveUnitsPerBox,
      salePresentations: product.salePresentations,
    ),
  );
}

/// Costo por unidad base (2 decimales) desde costo en presentación de referencia.
///
/// Evita truncar con `~/` (ej. 37000÷24 → 1541 → ×24 = 36984).
num costPerBaseUnitFromPresentationCost({
  required int costPresentationCop,
  required int referenceConversionFactor,
}) {
  if (costPresentationCop <= 0 || referenceConversionFactor < 1) return 0;
  final perUnit = costPresentationCop / referenceConversionFactor;
  return (perUnit * 100).round() / 100;
}

/// Costo COP de presentación: `round(cost_per_base × factor)` a entero COP.
int presentationCostCop({
  required num costPerBaseUnitCop,
  required int conversionFactor,
}) {
  if (costPerBaseUnitCop <= 0 || conversionFactor < 1) return 0;
  return (costPerBaseUnitCop * conversionFactor).round();
}

/// Margen bruto % entero desde precio y costo de presentación (relleno al editar).
int marginPercentFromSalePrice({
  required int salePriceCop,
  required int costPresentationCop,
}) {
  if (salePriceCop <= 0 || costPresentationCop <= 0) return 0;
  return ((salePriceCop - costPresentationCop) * 100 / salePriceCop).round();
}

/// Etiqueta «MARGEN EST.» del sheet: margen bruto % o `--` si falta precio/costo.
String estimatedMarginPercentLabel({
  required int salePriceCop,
  required int costPresentationCop,
}) {
  if (salePriceCop <= 0 || costPresentationCop <= 0) return '--%';
  return '${marginPercentFromSalePrice(
    salePriceCop: salePriceCop,
    costPresentationCop: costPresentationCop,
  )}%';
}

/// Margen bruto COP = precio − costo presentación.
int grossMarginCop({
  required int salePriceCop,
  required int costPresentationCop,
}) => salePriceCop - costPresentationCop;

/// Ganancia bruta por canal para la vista informativa de presentaciones.
class PresentationChannelProfit {
  const PresentationChannelProfit({
    required this.channelLabel,
    required this.salePriceCop,
    required this.marginCop,
    required this.marginPercentLabel,
  });

  final String channelLabel;
  final int salePriceCop;
  final int marginCop;
  final String marginPercentLabel;
}

/// Líneas de ganancia por presentación según [mode] y precios definidos.
List<PresentationChannelProfit> presentationChannelProfits({
  required SalePresentationModel presentation,
  required ProductPricingUiMode mode,
  required num costPerBaseUnitCop,
}) {
  final cost = presentationCostCop(
    costPerBaseUnitCop: costPerBaseUnitCop,
    conversionFactor: presentation.conversionFactor,
  );
  final lines = <PresentationChannelProfit>[];

  void addChannel(String label, int salePriceCop) {
    if (salePriceCop <= 0) return;
    lines.add(
      PresentationChannelProfit(
        channelLabel: label,
        salePriceCop: salePriceCop,
        marginCop: grossMarginCop(
          salePriceCop: salePriceCop,
          costPresentationCop: cost,
        ),
        marginPercentLabel: estimatedMarginPercentLabel(
          salePriceCop: salePriceCop,
          costPresentationCop: cost,
        ),
      ),
    );
  }

  switch (mode) {
    case ProductPricingUiMode.single:
      addChannel('Precio venta', presentation.priceSingleCop);
    case ProductPricingUiMode.coldOnly:
      addChannel('Precio fría', presentation.priceColdCop);
    case ProductPricingUiMode.ambientOnly:
      addChannel('Precio clima', presentation.priceAmbientCop);
    case ProductPricingUiMode.dual:
      addChannel('Precio fría', presentation.priceColdCop);
      addChannel('Precio clima', presentation.priceAmbientCop);
  }
  return lines;
}

/// Promedio de márgenes brutos COP en canales activos con precio > 0.
int averageGrossMarginCop({
  required ProductPricingUiMode mode,
  required int priceSingleCop,
  required int priceColdCop,
  required int priceAmbientCop,
  required int costPresentationCop,
}) {
  final margins = <int>[];
  switch (mode) {
    case ProductPricingUiMode.single:
      if (priceSingleCop > 0) {
        margins.add(
          grossMarginCop(
            salePriceCop: priceSingleCop,
            costPresentationCop: costPresentationCop,
          ),
        );
      }
    case ProductPricingUiMode.coldOnly:
      if (priceColdCop > 0) {
        margins.add(
          grossMarginCop(
            salePriceCop: priceColdCop,
            costPresentationCop: costPresentationCop,
          ),
        );
      }
    case ProductPricingUiMode.ambientOnly:
      if (priceAmbientCop > 0) {
        margins.add(
          grossMarginCop(
            salePriceCop: priceAmbientCop,
            costPresentationCop: costPresentationCop,
          ),
        );
      }
    case ProductPricingUiMode.dual:
      if (priceColdCop > 0) {
        margins.add(
          grossMarginCop(
            salePriceCop: priceColdCop,
            costPresentationCop: costPresentationCop,
          ),
        );
      }
      if (priceAmbientCop > 0) {
        margins.add(
          grossMarginCop(
            salePriceCop: priceAmbientCop,
            costPresentationCop: costPresentationCop,
          ),
        );
      }
  }
  if (margins.isEmpty) return 0;
  return margins.reduce((a, b) => a + b) ~/ margins.length;
}

/// Precio sugerido desde margen % (delega en [ProductModel]).
int suggestedSalePriceCop({
  required int costPresentationCop,
  required int marginPercent,
}) => ProductModel.suggestedPriceFromCostAndMarginPercent(
  costPresentationCop,
  marginPercent,
);

/// Prellena cantidades de calculadora al editar a partir de [totalStockUnits].
///
/// Regla visual: **total base = Σ (cantidad × factor)** y cada fila muestra su cantidad.
/// Si las cantidades guardadas en presentaciones suman exactamente [totalStockUnits],
/// se conservan (desglose persistido). Si no coinciden —p. ej. el stock cambió por
/// ventas/compras y solo se actualizó `stockUnits`— se reparte de mayor a menor factor.
List<SalePresentationModel> hydratePresentationStockFromTotal({
  required List<SalePresentationModel> presentations,
  required int totalStockUnits,
}) {
  if (totalStockUnits <= 0 || presentations.isEmpty) {
    return List<SalePresentationModel>.from(presentations);
  }
  if (presentations.any((p) => p.stockQuantity > 0)) {
    final fromStored = totalStockUnitsFromPresentations(presentations);
    if (fromStored == totalStockUnits) {
      return List<SalePresentationModel>.from(presentations);
    }
  }

  final quantities = distributedPresentationQuantities(
    presentations: presentations,
    totalStockUnits: totalStockUnits,
  );

  return [
    for (var i = 0; i < presentations.length; i++)
      presentations[i].copyWith(stockQuantity: quantities[i]),
  ];
}

/// Reparte [totalStockUnits] de mayor a menor factor de conversión.
///
/// El sobrante que no completa la siguiente presentación se acumula en la de
/// menor factor (p. ej. 76 und con caja×24 → 3 cajas y 4 und, sin sixpack).
List<int> distributedPresentationQuantities({
  required List<SalePresentationModel> presentations,
  required int totalStockUnits,
}) {
  if (presentations.isEmpty || totalStockUnits <= 0) {
    return List<int>.filled(presentations.length, 0);
  }

  final byIndexFactor = <int, int>{
    for (var i = 0; i < presentations.length; i++)
      i: normalizedPresentationConversionFactor(
        presentations[i].conversionFactor,
      ),
  };

  final order = byIndexFactor.keys.toList()
    ..sort((a, b) => byIndexFactor[b]!.compareTo(byIndexFactor[a]!));

  var remaining = totalStockUnits;
  final quantities = List<int>.filled(presentations.length, 0);

  for (final i in order) {
    if (remaining <= 0) break;
    final factor = byIndexFactor[i]!;
    final q = remaining ~/ factor;
    quantities[i] = q;
    remaining -= q * factor;
  }

  if (remaining > 0) {
    quantities[order.last] += remaining;
  }

  return quantities;
}

/// Factor de conversión a unidad base; mínimo 1 (evita división por 0).
int normalizedPresentationConversionFactor(int conversionFactor) =>
    conversionFactor < 1 ? 1 : conversionFactor;

/// `stock_units = Σ (cantidad_i × conversion_factor_i)`.
int totalStockUnitsFromPresentations(List<SalePresentationModel> items) {
  var total = 0;
  for (final p in items) {
    if (p.stockQuantity > 0 && p.conversionFactor > 0) {
      total += p.stockQuantity * p.conversionFactor;
    }
  }
  return total;
}

/// Construye modelo de dominio desde el resultado del bottom sheet.
SalePresentationModel salePresentationFromDraft({
  required SalePresentationDraft draft,
  required ProductPricingUiMode mode,
  String? id,
  int stockQuantity = 0,
}) {
  final presId = id ?? 'pres_${DateTime.now().millisecondsSinceEpoch}';
  switch (mode) {
    case ProductPricingUiMode.single:
      return SalePresentationModel(
        id: presId,
        name: draft.nombre,
        conversionFactor: draft.conversionFactor,
        barcode: _normalizeBarcode(draft.barcode),
        priceSingleCop: draft.precioFrioCop > 0
            ? draft.precioFrioCop
            : draft.precioClimaCop,
        stockQuantity: stockQuantity,
        priceIsManualSingle: draft.priceIsManualSingle,
      );
    case ProductPricingUiMode.coldOnly:
      return SalePresentationModel(
        id: presId,
        name: draft.nombre,
        conversionFactor: draft.conversionFactor,
        barcode: _normalizeBarcode(draft.barcode),
        priceColdCop: draft.precioFrioCop,
        stockQuantity: stockQuantity,
        priceIsManualCold: draft.priceIsManualCold,
      );
    case ProductPricingUiMode.ambientOnly:
      return SalePresentationModel(
        id: presId,
        name: draft.nombre,
        conversionFactor: draft.conversionFactor,
        barcode: _normalizeBarcode(draft.barcode),
        priceAmbientCop: draft.precioClimaCop,
        stockQuantity: stockQuantity,
        priceIsManualAmbient: draft.priceIsManualAmbient,
      );
    case ProductPricingUiMode.dual:
      return SalePresentationModel(
        id: presId,
        name: draft.nombre,
        conversionFactor: draft.conversionFactor,
        barcode: _normalizeBarcode(draft.barcode),
        priceColdCop: draft.precioFrioCop,
        priceAmbientCop: draft.precioClimaCop,
        stockQuantity: stockQuantity,
        priceIsManualCold: draft.priceIsManualCold,
        priceIsManualAmbient: draft.priceIsManualAmbient,
      );
  }
}

/// Tras cambiar el costo base, recalcula precios de presentaciones cuyo canal no es manual.
List<SalePresentationModel> refreshPresentationsPricesAfterCostChange({
  required List<SalePresentationModel> items,
  required ProductPricingUiMode mode,
  required num costPerBaseUnitCop,
}) {
  if (costPerBaseUnitCop <= 0) return items;

  return items.map((p) {
    final cost = p.costPresentationCop(costPerBaseUnitCop);
    if (cost <= 0) return p;

    switch (mode) {
      case ProductPricingUiMode.single:
        if (p.priceIsManualSingle || p.priceSingleCop <= 0) return p;
        final margin = marginPercentFromSalePrice(
          salePriceCop: p.priceSingleCop,
          costPresentationCop: cost,
        );
        return p.copyWith(
          priceSingleCop: suggestedSalePriceCop(
            costPresentationCop: cost,
            marginPercent: margin,
          ),
        );
      case ProductPricingUiMode.coldOnly:
        if (p.priceIsManualCold || p.priceColdCop <= 0) return p;
        final margin = marginPercentFromSalePrice(
          salePriceCop: p.priceColdCop,
          costPresentationCop: cost,
        );
        return p.copyWith(
          priceColdCop: suggestedSalePriceCop(
            costPresentationCop: cost,
            marginPercent: margin,
          ),
        );
      case ProductPricingUiMode.ambientOnly:
        if (p.priceIsManualAmbient || p.priceAmbientCop <= 0) return p;
        final margin = marginPercentFromSalePrice(
          salePriceCop: p.priceAmbientCop,
          costPresentationCop: cost,
        );
        return p.copyWith(
          priceAmbientCop: suggestedSalePriceCop(
            costPresentationCop: cost,
            marginPercent: margin,
          ),
        );
      case ProductPricingUiMode.dual:
        var next = p;
        if (!p.priceIsManualCold && p.priceColdCop > 0) {
          final m = marginPercentFromSalePrice(
            salePriceCop: p.priceColdCop,
            costPresentationCop: cost,
          );
          next = next.copyWith(
            priceColdCop: suggestedSalePriceCop(
              costPresentationCop: cost,
              marginPercent: m,
            ),
          );
        }
        if (!p.priceIsManualAmbient && p.priceAmbientCop > 0) {
          final m = marginPercentFromSalePrice(
            salePriceCop: p.priceAmbientCop,
            costPresentationCop: cost,
          );
          next = next.copyWith(
            priceAmbientCop: suggestedSalePriceCop(
              costPresentationCop: cost,
              marginPercent: m,
            ),
          );
        }
        return next;
    }
  }).toList();
}

String? _normalizeBarcode(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  return trimmed.isEmpty ? null : trimmed;
}
