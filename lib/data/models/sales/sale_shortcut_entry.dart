import 'package:punto_frio_donde_angel/data/models/general/temperature.dart';

/// Atajo de venta: producto + presentación + temperatura con métrica de frecuencia.
///
/// Solo líneas con [salePresentationId] (productos configurables); no soporta
/// ventas históricas legacy sin presentación.
class SaleShortcutEntry {
  const SaleShortcutEntry({
    required this.productId,
    required this.productName,
    required this.temperature,
    required this.salePresentationId,
    this.presentationName,
    this.score = 0,
    this.lastSoldAt,
  });

  final String productId;
  final String productName;
  final String temperature;
  final String salePresentationId;
  final String? presentationName;
  final int score;
  final DateTime? lastSoldAt;

  /// Clave estable para fusionar líneas equivalentes en ranking/recientes.
  String get lineKey => '$productId|$salePresentationId|$temperature';

  /// Texto compacto para chips de atajo.
  String get chipLabel {
    final name = productName.trim();
    final pres = presentationName?.trim();
    if (pres != null && pres.isNotEmpty) {
      return '$name · $pres';
    }
    return name;
  }

  String get chipLabelName => productName.trim();
  String? get chipLabelPresentation => presentationName?.trim();
  String? get chipLabelTemperature => temperatureEnum.label;

  Temperature get temperatureEnum => Temperature.fromString(temperature);

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'product_name': productName,
      'temperature': temperature,
      'sale_presentation_id': salePresentationId,
      if (presentationName != null) 'presentation_name': presentationName,
      'score': score,
      if (lastSoldAt != null) 'last_sold_at': lastSoldAt!.toIso8601String(),
    };
  }

  /// Parsea un atajo; retorna `null` si falta `sale_presentation_id`.
  static SaleShortcutEntry? tryFromMap(Map<String, dynamic> map) {
    final presId = (map['sale_presentation_id'] as String?)?.trim() ?? '';
    if (presId.isEmpty) return null;

    final lastRaw = map['last_sold_at'];
    DateTime? lastSoldAt;
    if (lastRaw is String && lastRaw.isNotEmpty) {
      lastSoldAt = DateTime.tryParse(lastRaw);
    }
    final productId = map['product_id'] as String? ?? '';
    if (productId.isEmpty) return null;

    return SaleShortcutEntry(
      productId: productId,
      productName: map['product_name'] as String? ?? '',
      temperature: map['temperature'] as String? ?? Temperature.cold.value,
      salePresentationId: presId,
      presentationName: map['presentation_name'] as String?,
      score: (map['score'] as num?)?.toInt() ?? 0,
      lastSoldAt: lastSoldAt,
    );
  }

  SaleShortcutEntry copyWith({
    String? productId,
    String? productName,
    String? temperature,
    String? salePresentationId,
    String? presentationName,
    int? score,
    DateTime? lastSoldAt,
  }) {
    return SaleShortcutEntry(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      temperature: temperature ?? this.temperature,
      salePresentationId: salePresentationId ?? this.salePresentationId,
      presentationName: presentationName ?? this.presentationName,
      score: score ?? this.score,
      lastSoldAt: lastSoldAt ?? this.lastSoldAt,
    );
  }
}

/// Señal mínima de una línea vendida para actualizar atajos.
class SaleShortcutSignal {
  const SaleShortcutSignal({
    required this.productId,
    required this.productName,
    required this.temperature,
    required this.salePresentationId,
    required this.unitsDeducted,
    required this.soldAt,
    this.presentationName,
  });

  final String productId;
  final String productName;
  final String temperature;
  final String salePresentationId;
  final int unitsDeducted;
  final DateTime soldAt;
  final String? presentationName;

  SaleShortcutEntry toEntry({required int score}) {
    return SaleShortcutEntry(
      productId: productId,
      productName: productName,
      temperature: temperature,
      salePresentationId: salePresentationId,
      presentationName: presentationName,
      score: score,
      lastSoldAt: soldAt,
    );
  }
}

/// Origen de los atajos mostrados en ventas.
enum SalesShortcutSource { local, remote, computed, empty }
