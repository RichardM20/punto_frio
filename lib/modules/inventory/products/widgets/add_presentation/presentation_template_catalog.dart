import 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart';

export 'package:punto_frio_donde_angel/core/catalog/product_base_unit_catalog.dart'
    show conversionSuffixForBaseUnit;

/// Plantilla de presentación de venta (catálogo Fase 1 en código).
typedef PresentationTemplate = ({String id, String label, int conversionFactor});

/// Id de plantilla «Caja» en catálogo de presentaciones (unidad base `unidad`).
const String kPresentationTemplateCaja = 'caja';

/// Unidades por caja por defecto al referenciar costo o prellenar plantilla caja.
const int kDefaultUnitsPerBox = 24;

/// Etiqueta del dropdown de presentación según unidad base.
String presentationDropdownLabelForBaseUnit(String baseUnitType) {
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return 'Presentación de gramos';
    case kBaseUnitMililitros:
      return 'Presentación de mililitros';
    default:
      return 'Presentación de unidades';
  }
}

/// Etiqueta del campo de costo en datos básicos según plantilla de referencia.
String costInputLabelForTemplate(String templateLabel) =>
    'COSTO POR ${templateLabel.toUpperCase()} (COP)';

/// Catálogo cerrado por [baseUnitType] (ver MODULE_SPEC / productos configurables).
///
/// Plantilla «Caja» arranca con [unitsPerBox] (default 24); el factor final se edita en el modal.
List<PresentationTemplate> presentationTemplatesForBaseUnit(
  String baseUnitType, {
  int unitsPerBox = kDefaultUnitsPerBox,
}) {
  final boxFactor = unitsPerBox < 1 ? kDefaultUnitsPerBox : unitsPerBox;
  switch (baseUnitType) {
    case kBaseUnitGramos:
      return const [
        (id: 'unidad', label: 'Unidad', conversionFactor: 1),
        (id: 'gramos', label: 'Gramos', conversionFactor: 1),
        (id: 'kilogramos', label: 'Kilogramos', conversionFactor: 1000),
        (id: 'toneladas', label: 'Toneladas', conversionFactor: 1000000),
      ];
    case kBaseUnitMililitros:
      return const [
        (id: 'mililitros', label: 'Mililitros', conversionFactor: 1),
        (id: 'litro', label: 'Litro', conversionFactor: 1000),
        (id: 'galon', label: 'Galón', conversionFactor: 3785),
      ];
    default:
      return [
        (id: 'unidad', label: 'Unidad', conversionFactor: 1),
        (id: 'sixpack', label: 'Sixpack', conversionFactor: 6),
        (id: 'docena', label: 'Docena', conversionFactor: 12),
        (
          id: kPresentationTemplateCaja,
          label: 'Caja',
          conversionFactor: boxFactor,
        ),
      ];
  }
}

/// Asegura un [templateId] válido para el dropdown «Costo referido a» según [baseUnitType].
///
/// Evita assert de Flutter cuando el doc trae `unidad` pero la base es ml/g, etc.
String normalizeCostReferenceTemplateId({
  required String baseUnitType,
  required String? templateId,
  int unitsPerBox = kDefaultUnitsPerBox,
}) {
  final catalog = presentationTemplatesForBaseUnit(
    baseUnitType,
    unitsPerBox: unitsPerBox,
  );
  if (catalog.isEmpty) return 'unidad';

  final id = templateId?.trim();
  if (id != null && id.isNotEmpty && catalog.any((t) => t.id == id)) {
    return id;
  }
  if (baseUnitType == kBaseUnitGramos && id == 'unidad') return 'gramos';
  if (baseUnitType == kBaseUnitMililitros && id == 'unidad') {
    return 'mililitros';
  }

  return switch (baseUnitType) {
    kBaseUnitGramos => 'gramos',
    kBaseUnitMililitros => 'mililitros',
    _ => catalog.first.id,
  };
}

/// Busca plantilla por [id] en [catalog]; `null` si [id] es null o no existe.
PresentationTemplate? templateById(
  List<PresentationTemplate> catalog,
  String? id,
) {
  if (id == null) return null;
  for (final t in catalog) {
    if (t.id == id) return t;
  }
  return null;
}

/// Plantilla del catálogo que mejor coincide al editar (nombre, luego factor).
String? templateIdForPresentation({
  required String presentationName,
  required int conversionFactor,
  required List<PresentationTemplate> catalog,
}) {
  for (final t in catalog) {
    if (t.label == presentationName) return t.id;
  }
  for (final t in catalog) {
    if (t.conversionFactor == conversionFactor) return t.id;
  }
  return catalog.isNotEmpty ? catalog.first.id : null;
}
