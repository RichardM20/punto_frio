/// Unidad base del producto (inventario en `stock_units`).
typedef BaseUnitEntry = ({String id, String label});

const String kBaseUnitUnidad = 'unidad';
const String kBaseUnitGramos = 'gramos';
const String kBaseUnitMililitros = 'mililitros';

const List<BaseUnitEntry> kBaseUnits = [
  (id: kBaseUnitUnidad, label: 'Unidad'),
  (id: kBaseUnitGramos, label: 'Gramos'),
  (id: kBaseUnitMililitros, label: 'Mililitros'),
];

BaseUnitEntry? baseUnitById(String? id) {
  if (id == null) return null;
  for (final u in kBaseUnits) {
    if (u.id == id) return u;
  }
  return null;
}

/// Sufijo del factor de conversión en presentaciones y calculadora.
String conversionSuffixForBaseUnit(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'g';
    case kBaseUnitMililitros:
      return 'ml';
    default:
      return 'Unds';
  }
}

/// Etiqueta del campo costo en datos básicos.
String costPerBaseUnitLabel(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'COSTO POR GRAMO (COP)';
    case kBaseUnitMililitros:
      return 'COSTO POR MILILITRO (COP)';
    default:
      return 'COSTO POR UNIDAD (COP)';
  }
}

/// Título de la sección «Presentaciones de venta» en pantalla principal.
String presentationsSectionTitle(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'Presentaciones de gramos';
    case kBaseUnitMililitros:
      return 'Presentaciones de mililitros';
    default:
      return 'Presentaciones de unidades';
  }
}

/// Subtítulo del total en calculadora de stock (pie azul).
String stockTotalBaseLabel(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'GRAMOS';
    case kBaseUnitMililitros:
      return 'MILILITROS';
    default:
      return 'UNIDADES';
  }
}

/// Etiqueta del campo stock mínimo según [baseUnitType] (misma unidad que `stock_units`).
String minimumStockInputLabel(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'STOCK MÍNIMO (GRAMOS)';
    case kBaseUnitMililitros:
      return 'STOCK MÍNIMO (MILILITROS)';
    default:
      return 'STOCK MÍNIMO (UNIDADES)';
  }
}

/// Subtítulo bajo el título del campo stock mínimo en la calculadora.
String minimumStockFieldSubtitle(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'Alerta de reabastecimiento en gramos (unidad base)';
    case kBaseUnitMililitros:
      return 'Alerta de reabastecimiento en mililitros (unidad base)';
    default:
      return 'Alerta de reabastecimiento en unidades base';
  }
}
