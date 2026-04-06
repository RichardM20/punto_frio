import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo resumido de una venta registrada.
class SaleModel {
  final String id;
  final DateTime date;
  final String description;
  final int itemsCount;
  final int total;

  /// Crea la entidad de venta con sus datos agregados.
  SaleModel({
    required this.id,
    required this.date,
    required this.description,
    required this.itemsCount,
    required this.total,
  });

  /// Construye una venta desde un documento de Firestore serializado.
  factory SaleModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    return SaleModel(
      id: data['id'] as String? ?? '',
      date: (data['date'] as Timestamp).toDate(),
      description: data['description'] ?? '',
      itemsCount: data['items_count'] ?? 0,
      total: data['total'] ?? 0,
    );
  }
}

/// Modelo de detalle por producto dentro de una venta.
class SaleDetailModel {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final int subtotal;
  final String temperature;
  final String unitType;
  final int unitsDeducted;

  /// Crea un detalle de venta con trazabilidad de stock.
  SaleDetailModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.subtotal,
    required this.temperature,
    required this.unitType,
    required this.unitsDeducted,
  });

  /// Construye un detalle de venta desde un mapa de Firestore.
  ///
  /// `unitsDeducted` representa unidades individuales descontadas de
  /// `stockUnits`, ya convertidas desde la presentación vendida.
  factory SaleDetailModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    return SaleDetailModel(
      id: data['id'] as String? ?? '',
      productId: data['product_id'] ?? '',
      productName: data['product_name'] ?? '',
      quantity: data['quantity'] ?? 0,
      subtotal: data['subtotal'] ?? 0,
      temperature: data['temperature'] ?? '',
      unitType: data['unit_type'] ?? '',
      unitsDeducted: data['units_deducted'] ?? 0,
    );
  }
}
