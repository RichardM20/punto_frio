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
