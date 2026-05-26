/// Modo de precios en UI según toggles frío / clima (ver MODULE_SPEC).
enum ProductPricingUiMode {
  single,
  coldOnly,
  ambientOnly,
  dual,
}

/// Deriva el modo desde toggles del formulario.
ProductPricingUiMode productPricingUiMode({
  required bool sellCold,
  required bool sellAmbient,
}) {
  if (!sellCold && !sellAmbient) return ProductPricingUiMode.single;
  if (sellCold && sellAmbient) return ProductPricingUiMode.dual;
  if (sellCold) return ProductPricingUiMode.coldOnly;
  return ProductPricingUiMode.ambientOnly;
}

/// Valor persistido recomendado en `pricing_mode`.
/// Lee `pricing_mode` de Firestore; legacy sin campo → [ProductPricingUiMode.dual].
ProductPricingUiMode pricingUiModeFromFirestore({
  required String? pricingMode,
  required bool sellCold,
  required bool sellAmbient,
}) {
  switch (pricingMode) {
    case 'single':
      return ProductPricingUiMode.single;
    case 'cold_only':
      return ProductPricingUiMode.coldOnly;
    case 'ambient_only':
      return ProductPricingUiMode.ambientOnly;
    case 'dual':
      return ProductPricingUiMode.dual;
    default:
      return productPricingUiMode(sellCold: sellCold, sellAmbient: sellAmbient);
  }
}

String pricingModeFirestoreValue(ProductPricingUiMode mode) {
  switch (mode) {
    case ProductPricingUiMode.single:
      return 'single';
    case ProductPricingUiMode.coldOnly:
      return 'cold_only';
    case ProductPricingUiMode.ambientOnly:
      return 'ambient_only';
    case ProductPricingUiMode.dual:
      return 'dual';
  }
}
