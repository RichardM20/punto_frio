import 'package:punto_frio_donde_angel/data/models/general/presentation_enum.dart';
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
    product.isConfigurableProduct && product.salePresentations.isNotEmpty;

/// Paso de temperatura solo en modo dual; legacy siempre lo muestra.
bool saleLineNeedsTemperatureStep(ProductModel product) {
  if (!isConfigurableSaleProduct(product)) return true;
  return product.pricingUiMode == ProductPricingUiMode.dual;
}

/// Temperatura por defecto cuando el paso de temperatura se omite.
Temperature defaultTemperatureForSale(ProductModel product) {
  if (!isConfigurableSaleProduct(product)) {
    return Temperature.cold;
  }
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

/// Temperatura para alta rápida: en dual usa la del grid; si no, la del modo de precio.
Temperature temperatureForQuickSaleAdd({
  required ProductModel product,
  required Temperature selectedOnSalesGrid,
}) {
  if (!isConfigurableSaleProduct(product)) {
    return selectedOnSalesGrid;
  }
  if (saleLineNeedsTemperatureStep(product)) {
    return selectedOnSalesGrid;
  }
  return defaultTemperatureForSale(product);
}

/// Legacy: cuenta presentaciones con precio > 0 para la temperatura del grid.
UnitType? soleLegacyUnitTypeWithPrice({
  required ProductModel product,
  required Temperature temperature,
}) {
  final isCold = temperature == Temperature.cold;
  UnitType? found;
  for (final u in UnitType.values) {
    if (product.getPrice(u, isCold) <= 0) continue;
    if (found != null) return null;
    found = u;
  }
  return found;
}

/// Datos para agregar al carrito sin abrir el sheet de venta (una sola presentación).
class QuickSaleLineAdd {
  const QuickSaleLineAdd.configurable({
    required this.temperature,
    required this.salePresentationId,
    required this.presentationDisplayName,
    required this.presentationConversionFactor,
    required this.unitPriceCop,
  }) : unitType = UnitType.unit;

  const QuickSaleLineAdd.legacy({
    required this.temperature,
    required this.unitType,
  }) : salePresentationId = null,
       presentationDisplayName = null,
       presentationConversionFactor = null,
       unitPriceCop = null;

  final Temperature temperature;
  final UnitType unitType;
  final String? salePresentationId;
  final String? presentationDisplayName;
  final int? presentationConversionFactor;
  final int? unitPriceCop;

  bool get isConfigurable =>
      salePresentationId != null && salePresentationId!.isNotEmpty;
}

/// Resuelve alta rápida al carrito si solo hay una presentación vendible.
///
/// Configurable: una entrada en [salePresentationPicks] (temperatura según modo/dual).
/// Legacy: una sola [UnitType] con precio > 0 para [selectedOnSalesGrid].
/// Retorna `null` si debe abrirse el sheet (0 o más de una opción).
QuickSaleLineAdd? resolveQuickSaleLineAdd({
  required ProductModel product,
  required Temperature selectedOnSalesGrid,
}) {
  if (isConfigurableSaleProduct(product)) {
    final temp = temperatureForQuickSaleAdd(
      product: product,
      selectedOnSalesGrid: selectedOnSalesGrid,
    );
    final pick = soleSalePresentationPick(product: product, temperature: temp);
    if (pick == null) return null;
    return QuickSaleLineAdd.configurable(
      temperature: temp,
      salePresentationId: pick.id,
      presentationDisplayName: pick.name,
      presentationConversionFactor: pick.conversionFactor,
      unitPriceCop: pick.priceCop,
    );
  }

  final soleUnit = soleLegacyUnitTypeWithPrice(
    product: product,
    temperature: selectedOnSalesGrid,
  );
  if (soleUnit == null) return null;
  return QuickSaleLineAdd.legacy(
    temperature: selectedOnSalesGrid,
    unitType: soleUnit,
  );
}

/// Etiqueta de temperatura en carrito/historial según modo del producto.
String saleTemperatureLabelForDisplay({
  required ProductModel product,
  required Temperature temperature,
}) {
  if (!isConfigurableSaleProduct(product)) {
    return temperature.label;
  }
  return switch (product.pricingUiMode) {
    ProductPricingUiMode.single => 'Precio único',
    ProductPricingUiMode.coldOnly => Temperature.cold.label,
    ProductPricingUiMode.ambientOnly => Temperature.ambient.label,
    ProductPricingUiMode.dual => temperature.label,
  };
}
