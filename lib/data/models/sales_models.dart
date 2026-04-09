import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo resumido de una venta registrada.
class SaleModel {
  final String id;
  final DateTime date;
  final String description;
  final int itemsCount;
  final int
  subtotalBeforeDiscount; // suma de subtotales antes de aplicar descuento
  final int discountAmount; // monto de descuento aplicado a la venta en COP
  final int totalFinal; // total final cobrado después del descuento
  final int total;
  final String paymentMethod; // metodo de pago (cash, bank, etc.)
  final String paymentMethodLabel; // nombre legible del método
  final String financialAccountId; // id de la cuenta financiera
  final String financialAccountName; // nombre de la cuenta

  /// Crea la entidad de venta con sus datos agregados.
  SaleModel({
    required this.id,
    required this.date,
    required this.description,
    required this.itemsCount,
    required this.subtotalBeforeDiscount,
    required this.discountAmount,
    required this.totalFinal,
    required this.total,
    required this.paymentMethod,
    required this.paymentMethodLabel,
    required this.financialAccountId,
    required this.financialAccountName,
  });

  /// Construye una venta desde un documento de Firestore serializado.
  factory SaleModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    return SaleModel(
      id: data['id'] as String? ?? '',
      date: (data['date'] as Timestamp).toDate(),
      description: data['description'] ?? '',
      itemsCount: data['items_count'] ?? 0,
      subtotalBeforeDiscount:
          (data['subtotal_before_discount'] as int?) ??
          (data['total'] as int?) ??
          0,
      discountAmount: (data['discount_amount'] as int?) ?? 0,
      totalFinal: (data['total_final'] as int?) ?? (data['total'] as int?) ?? 0,
      total: (data['total_final'] as int?) ?? (data['total'] as int?) ?? 0,
      paymentMethod: data['payment_method'] as String? ?? '',
      paymentMethodLabel: data['payment_method_label'] as String? ?? '',
      financialAccountId: data['financial_account_id'] as String? ?? '',
      financialAccountName: data['financial_account_name'] as String? ?? '',
    );
  }
}
