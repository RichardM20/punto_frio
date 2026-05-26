import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

import 'presentation_pricing_utils.dart';

/// Margen % y precio COP por canal en el bottom sheet de alta/edición de presentación.
///
/// Solo los campos del canal activo en [ProductPricingUiMode] se leen o escriben
/// en las funciones de sincronización; el resto conserva el valor de [input].
class PresentationSheetPricingValues {
  const PresentationSheetPricingValues({
    this.marginColdPercent = 0,
    this.marginAmbientPercent = 0,
    this.marginSinglePercent = 0,
    this.priceColdCop = 0,
    this.priceAmbientCop = 0,
    this.priceSingleCop = 0,
  });

  final int marginColdPercent;
  final int marginAmbientPercent;
  final int marginSinglePercent;
  final int priceColdCop;
  final int priceAmbientCop;
  final int priceSingleCop;
}

/// Factor de conversión desde el texto del campo (mínimo 1 si vacío o inválido).
int conversionFactorFromFieldText(String text) {
  final v = int.tryParse(text.trim());
  return v == null || v < 1 ? 1 : v;
}

/// Texto para el input de precio COP; cadena vacía si [salePriceCop] <= 0.
String salePriceTextForInput(int salePriceCop) {
  if (salePriceCop <= 0) return '';
  return salePriceCop.toString();
}

/// Precios sugeridos desde márgenes % (flujo **margen → precio**).
///
/// Usa [suggestedSalePriceCop] por canal visible en [mode].
/// Si [costPresentationCop] <= 0, devuelve [input] sin modificar precios.
PresentationSheetPricingValues suggestedPricesFromMarginPercents({
  required ProductPricingUiMode mode,
  required int costPresentationCop,
  required PresentationSheetPricingValues input,
}) {
  if (costPresentationCop <= 0) return input;

  var cold = input.priceColdCop;
  var ambient = input.priceAmbientCop;
  var single = input.priceSingleCop;

  switch (mode) {
    case ProductPricingUiMode.single:
      single = suggestedSalePriceCop(
        costPresentationCop: costPresentationCop,
        marginPercent: input.marginSinglePercent,
      );
    case ProductPricingUiMode.coldOnly:
      cold = suggestedSalePriceCop(
        costPresentationCop: costPresentationCop,
        marginPercent: input.marginColdPercent,
      );
    case ProductPricingUiMode.ambientOnly:
      ambient = suggestedSalePriceCop(
        costPresentationCop: costPresentationCop,
        marginPercent: input.marginAmbientPercent,
      );
    case ProductPricingUiMode.dual:
      cold = suggestedSalePriceCop(
        costPresentationCop: costPresentationCop,
        marginPercent: input.marginColdPercent,
      );
      ambient = suggestedSalePriceCop(
        costPresentationCop: costPresentationCop,
        marginPercent: input.marginAmbientPercent,
      );
  }

  return PresentationSheetPricingValues(
    marginColdPercent: input.marginColdPercent,
    marginAmbientPercent: input.marginAmbientPercent,
    marginSinglePercent: input.marginSinglePercent,
    priceColdCop: cold,
    priceAmbientCop: ambient,
    priceSingleCop: single,
  );
}

/// Márgenes % enteros desde precios manuales (flujo **precio → margen**).
///
/// Usa [marginPercentFromSalePrice]. Si [costPresentationCop] <= 0, devuelve [input].
PresentationSheetPricingValues marginPercentsFromSalePrices({
  required ProductPricingUiMode mode,
  required int costPresentationCop,
  required PresentationSheetPricingValues input,
}) {
  if (costPresentationCop <= 0) return input;

  var coldMargin = input.marginColdPercent;
  var ambientMargin = input.marginAmbientPercent;
  var singleMargin = input.marginSinglePercent;

  switch (mode) {
    case ProductPricingUiMode.single:
      singleMargin = marginPercentFromSalePrice(
        salePriceCop: input.priceSingleCop,
        costPresentationCop: costPresentationCop,
      );
    case ProductPricingUiMode.coldOnly:
      coldMargin = marginPercentFromSalePrice(
        salePriceCop: input.priceColdCop,
        costPresentationCop: costPresentationCop,
      );
    case ProductPricingUiMode.ambientOnly:
      ambientMargin = marginPercentFromSalePrice(
        salePriceCop: input.priceAmbientCop,
        costPresentationCop: costPresentationCop,
      );
    case ProductPricingUiMode.dual:
      coldMargin = marginPercentFromSalePrice(
        salePriceCop: input.priceColdCop,
        costPresentationCop: costPresentationCop,
      );
      ambientMargin = marginPercentFromSalePrice(
        salePriceCop: input.priceAmbientCop,
        costPresentationCop: costPresentationCop,
      );
  }

  return PresentationSheetPricingValues(
    marginColdPercent: coldMargin,
    marginAmbientPercent: ambientMargin,
    marginSinglePercent: singleMargin,
    priceColdCop: input.priceColdCop,
    priceAmbientCop: input.priceAmbientCop,
    priceSingleCop: input.priceSingleCop,
  );
}

/// Valores de margen % y precio al abrir el sheet en modo edición.
PresentationSheetPricingValues presentationSheetPricingFromPresentation({
  required SalePresentationModel presentation,
  required ProductPricingUiMode mode,
  required int costPresentationCop,
}) {
  var coldMargin = 0;
  var ambientMargin = 0;
  var singleMargin = 0;
  var coldPrice = 0;
  var ambientPrice = 0;
  var singlePrice = 0;

  switch (mode) {
    case ProductPricingUiMode.single:
      singlePrice = presentation.priceSingleCop;
      singleMargin = marginPercentFromSalePrice(
        salePriceCop: singlePrice,
        costPresentationCop: costPresentationCop,
      );
    case ProductPricingUiMode.coldOnly:
      coldPrice = presentation.priceColdCop;
      coldMargin = marginPercentFromSalePrice(
        salePriceCop: coldPrice,
        costPresentationCop: costPresentationCop,
      );
    case ProductPricingUiMode.ambientOnly:
      ambientPrice = presentation.priceAmbientCop;
      ambientMargin = marginPercentFromSalePrice(
        salePriceCop: ambientPrice,
        costPresentationCop: costPresentationCop,
      );
    case ProductPricingUiMode.dual:
      coldPrice = presentation.priceColdCop;
      ambientPrice = presentation.priceAmbientCop;
      coldMargin = marginPercentFromSalePrice(
        salePriceCop: coldPrice,
        costPresentationCop: costPresentationCop,
      );
      ambientMargin = marginPercentFromSalePrice(
        salePriceCop: ambientPrice,
        costPresentationCop: costPresentationCop,
      );
  }

  return PresentationSheetPricingValues(
    marginColdPercent: coldMargin,
    marginAmbientPercent: ambientMargin,
    marginSinglePercent: singleMargin,
    priceColdCop: coldPrice,
    priceAmbientCop: ambientPrice,
    priceSingleCop: singlePrice,
  );
}

/// Precios COP activos en [mode] (para promedios y tendencia del resumen del sheet).
({int priceSingleCop, int priceColdCop, int priceAmbientCop})
    activeSalePricesForSheetMode({
  required ProductPricingUiMode mode,
  required PresentationSheetPricingValues values,
}) {
  switch (mode) {
    case ProductPricingUiMode.single:
      return (
        priceSingleCop: values.priceSingleCop,
        priceColdCop: 0,
        priceAmbientCop: 0,
      );
    case ProductPricingUiMode.coldOnly:
      return (
        priceSingleCop: 0,
        priceColdCop: values.priceColdCop,
        priceAmbientCop: 0,
      );
    case ProductPricingUiMode.ambientOnly:
      return (
        priceSingleCop: 0,
        priceColdCop: 0,
        priceAmbientCop: values.priceAmbientCop,
      );
    case ProductPricingUiMode.dual:
      return (
        priceSingleCop: 0,
        priceColdCop: values.priceColdCop,
        priceAmbientCop: values.priceAmbientCop,
      );
  }
}

/// `true` si algún canal activo tiene margen bruto COP > 0 (icono tendencia del sheet).
bool presentationSheetHasPositiveMarginTrend({
  required ProductPricingUiMode mode,
  required int costPresentationCop,
  required PresentationSheetPricingValues values,
}) {
  final prices = activeSalePricesForSheetMode(mode: mode, values: values);
  final avg = averageGrossMarginCop(
    mode: mode,
    priceSingleCop: prices.priceSingleCop,
    priceColdCop: prices.priceColdCop,
    priceAmbientCop: prices.priceAmbientCop,
    costPresentationCop: costPresentationCop,
  );
  return avg > 0;
}
