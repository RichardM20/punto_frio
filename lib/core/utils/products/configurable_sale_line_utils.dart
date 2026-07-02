import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';
import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';

/// Opción de presentación para el sheet de venta (producto configurable).
class SalePresentationPick {
  const SalePresentationPick({
    required this.id,
    required this.name,
    required this.conversionFactor,
    required this.priceCop,
  });

  final String id;
  final String name;
  final int conversionFactor;
  final int priceCop;
}

/// Producto vendible con [ProductModel.salePresentations] no vacío.
bool isConfigurableSaleProduct(ProductModel product) =>
    product.salePresentations.isNotEmpty;

/// Paso de temperatura solo en modo dual.
bool saleLineNeedsTemperatureStep(ProductModel product) {
  return product.pricingUiMode == ProductPricingUiMode.dual;
}

/// Temperatura por defecto cuando el paso de temperatura se omite.
Temperature defaultTemperatureForSale(ProductModel product) {
  return switch (product.pricingUiMode) {
    ProductPricingUiMode.single => Temperature.cold,
    ProductPricingUiMode.coldOnly => Temperature.cold,
    ProductPricingUiMode.ambientOnly => Temperature.ambient,
    ProductPricingUiMode.dual => Temperature.cold,
  };
}

/// Precio COP de una presentación según [mode] y [temperature] (venta).
int salePriceCopForPresentation({
  required SalePresentationModel presentation,
  required ProductPricingUiMode mode,
  required Temperature temperature,
}) {
  switch (mode) {
    case ProductPricingUiMode.single:
      return presentation.priceSingleCop;
    case ProductPricingUiMode.coldOnly:
      return presentation.priceColdCop;
    case ProductPricingUiMode.ambientOnly:
      return presentation.priceAmbientCop;
    case ProductPricingUiMode.dual:
      return temperature == Temperature.cold
          ? presentation.priceColdCop
          : presentation.priceAmbientCop;
  }
}

/// Presentaciones con precio > 0 para mostrar en el sheet de venta.
List<SalePresentationPick> salePresentationPicks({
  required ProductModel product,
  required Temperature temperature,
}) {
  if (!isConfigurableSaleProduct(product)) return [];
  final mode = product.pricingUiMode;
  final out = <SalePresentationPick>[];
  for (final p in product.salePresentations) {
    final price = salePriceCopForPresentation(
      presentation: p,
      mode: mode,
      temperature: temperature,
    );
    if (price <= 0) continue;
    out.add(
      SalePresentationPick(
        id: p.id,
        name: p.name,
        conversionFactor: p.conversionFactor,
        priceCop: price,
      ),
    );
  }
  return out;
}

/// Única presentación vendible para [temperature], o `null` si hay 0 o más de 1.
SalePresentationPick? soleSalePresentationPick({
  required ProductModel product,
  required Temperature temperature,
}) {
  final picks = salePresentationPicks(
    product: product,
    temperature: temperature,
  );
  if (picks.length != 1) return null;
  return picks.first;
}

/// `true` si hay más de una presentación con precio vendible para [temperature].
bool hasMultipleVendableSalePresentations({
  required ProductModel product,
  required Temperature temperature,
}) {
  return salePresentationPicks(product: product, temperature: temperature).length >
      1;
}

/// Presentación concreta para [temperature], o `null` si no tiene precio vendible.
SalePresentationPick? salePresentationPickById({
  required ProductModel product,
  required Temperature temperature,
  required String presentationId,
}) {
  if (!isConfigurableSaleProduct(product)) return null;
  for (final p in product.salePresentations) {
    if (p.id != presentationId) continue;
    final price = salePriceCopForPresentation(
      presentation: p,
      mode: product.pricingUiMode,
      temperature: temperature,
    );
    if (price <= 0) return null;
    return SalePresentationPick(
      id: p.id,
      name: p.name,
      conversionFactor: p.conversionFactor,
      priceCop: price,
    );
  }
  return null;
}

/// Temperatura para alta rápida: en dual usa la del grid; si no, la del modo de precio.
Temperature temperatureForQuickSaleAdd({
  required ProductModel product,
  required Temperature selectedOnSalesGrid,
}) {
  if (saleLineNeedsTemperatureStep(product)) {
    return selectedOnSalesGrid;
  }
  return defaultTemperatureForSale(product);
}

/// Datos para agregar al carrito sin abrir el sheet de venta (una sola presentación).
class QuickSaleLineAdd {
  const QuickSaleLineAdd({
    required this.temperature,
    required this.salePresentationId,
    required this.presentationDisplayName,
    required this.presentationConversionFactor,
    required this.unitPriceCop,
  });

  final Temperature temperature;
  final String salePresentationId;
  final String presentationDisplayName;
  final int presentationConversionFactor;
  final int unitPriceCop;
}

/// Resuelve alta rápida para una presentación concreta (p. ej. escáner / barcode / atajo).
///
/// No exige una sola presentación vendible: [presentationId] identifica la fila.
/// En modo dual retorna `null` salvo que [knownTemperature] venga del atajo o historial.
QuickSaleLineAdd? resolveQuickSaleLineAddForPresentation({
  required ProductModel product,
  required String presentationId,
  required Temperature selectedOnSalesGrid,
  Temperature? knownTemperature,
}) {
  if (!isConfigurableSaleProduct(product)) return null;
  if (saleLineNeedsTemperatureStep(product) && knownTemperature == null) {
    return null;
  }

  final temp = knownTemperature ??
      temperatureForQuickSaleAdd(
        product: product,
        selectedOnSalesGrid: selectedOnSalesGrid,
      );
  final pick = salePresentationPickById(
    product: product,
    temperature: temp,
    presentationId: presentationId,
  );
  if (pick == null) return null;
  return QuickSaleLineAdd(
    temperature: temp,
    salePresentationId: pick.id,
    presentationDisplayName: pick.name,
    presentationConversionFactor: pick.conversionFactor,
    unitPriceCop: pick.priceCop,
  );
}

/// Resuelve alta rápida al carrito si solo hay una presentación vendible.
///
/// Retorna `null` si debe abrirse el sheet (0 o más de una opción).
QuickSaleLineAdd? resolveQuickSaleLineAdd({
  required ProductModel product,
  required Temperature selectedOnSalesGrid,
}) {
  if (!isConfigurableSaleProduct(product)) return null;

  final temp = temperatureForQuickSaleAdd(
    product: product,
    selectedOnSalesGrid: selectedOnSalesGrid,
  );
  final pick = soleSalePresentationPick(product: product, temperature: temp);
  if (pick == null) return null;
  return QuickSaleLineAdd(
    temperature: temp,
    salePresentationId: pick.id,
    presentationDisplayName: pick.name,
    presentationConversionFactor: pick.conversionFactor,
    unitPriceCop: pick.priceCop,
  );
}

/// Etiqueta de temperatura en carrito/historial según modo del producto.
String saleTemperatureLabelForDisplay({
  required ProductModel product,
  required Temperature temperature,
}) {
  return switch (product.pricingUiMode) {
    ProductPricingUiMode.single => 'Precio único',
    ProductPricingUiMode.coldOnly => Temperature.cold.label,
    ProductPricingUiMode.ambientOnly => Temperature.ambient.label,
    ProductPricingUiMode.dual => temperature.label,
  };
}
