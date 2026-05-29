import 'package:punto_frio_donde_angel/data/models/inventory/product_pricing_ui_mode.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/sale_presentation_model.dart';

/// Serializa [SalePresentationModel] al documento embebido `sale_presentations[]`.
Map<String, dynamic> salePresentationToFirestore(
  SalePresentationModel presentation,
  ProductPricingUiMode mode,
) {
  final map = <String, dynamic>{
    'id': presentation.id,
    'name': presentation.name,
    'conversion_factor': presentation.conversionFactor,
    'stock_quantity': presentation.stockQuantity,
  };
  if (presentation.barcode != null && presentation.barcode!.trim().isNotEmpty) {
    map['barcode'] = presentation.barcode!.trim();
  }
  switch (mode) {
    case ProductPricingUiMode.single:
      map['price_single_cop'] = presentation.priceSingleCop;
      if (presentation.priceIsManualSingle) {
        map['price_is_manual_single'] = true;
      }
    case ProductPricingUiMode.coldOnly:
      map['price_cold_cop'] = presentation.priceColdCop;
      if (presentation.priceIsManualCold) {
        map['price_is_manual_cold'] = true;
      }
    case ProductPricingUiMode.ambientOnly:
      map['price_ambient_cop'] = presentation.priceAmbientCop;
      if (presentation.priceIsManualAmbient) {
        map['price_is_manual_ambient'] = true;
      }
    case ProductPricingUiMode.dual:
      map['price_cold_cop'] = presentation.priceColdCop;
      map['price_ambient_cop'] = presentation.priceAmbientCop;
      if (presentation.priceIsManualCold) {
        map['price_is_manual_cold'] = true;
      }
      if (presentation.priceIsManualAmbient) {
        map['price_is_manual_ambient'] = true;
      }
  }
  return map;
}

bool _boolField(Map<String, dynamic> json, String key) => json[key] == true;

/// Lee una presentación desde Firestore; precios inactivos en [mode] quedan en 0.
SalePresentationModel salePresentationFromFirestore(
  Map<String, dynamic> json,
  ProductPricingUiMode mode,
) {
  int intField(String key) {
    final v = json[key];
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  String? optionalBarcode(String key) {
    final raw = json[key];
    if (raw == null) return null;
    final s = raw is String ? raw.trim() : raw.toString().trim();
    return s.isEmpty ? null : s;
  }

  return SalePresentationModel(
    id: json['id']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    conversionFactor: intField('conversion_factor'),
    barcode: optionalBarcode('barcode'),
    priceSingleCop: mode == ProductPricingUiMode.single
        ? intField('price_single_cop')
        : 0,
    priceColdCop:
        mode == ProductPricingUiMode.coldOnly ||
            mode == ProductPricingUiMode.dual
        ? intField('price_cold_cop')
        : 0,
    priceAmbientCop:
        mode == ProductPricingUiMode.ambientOnly ||
            mode == ProductPricingUiMode.dual
        ? intField('price_ambient_cop')
        : 0,
    priceIsManualSingle: mode == ProductPricingUiMode.single
        ? _boolField(json, 'price_is_manual_single')
        : false,
    priceIsManualCold:
        mode == ProductPricingUiMode.coldOnly ||
            mode == ProductPricingUiMode.dual
        ? _boolField(json, 'price_is_manual_cold')
        : false,
    priceIsManualAmbient:
        mode == ProductPricingUiMode.ambientOnly ||
            mode == ProductPricingUiMode.dual
        ? _boolField(json, 'price_is_manual_ambient')
        : false,
    stockQuantity: intField('stock_quantity'),
  );
}

List<SalePresentationModel> salePresentationsFromFirestore(
  dynamic raw,
  ProductPricingUiMode mode,
) {
  if (raw is! List) return [];
  final out = <SalePresentationModel>[];
  for (final item in raw) {
    if (item is Map<String, dynamic>) {
      out.add(salePresentationFromFirestore(item, mode));
    } else if (item is Map) {
      out.add(
        salePresentationFromFirestore(
          Map<String, dynamic>.from(item),
          mode,
        ),
      );
    }
  }
  return out;
}
