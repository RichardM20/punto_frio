import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo resumido de una compra / surtido registrado.
///
/// Alineado con los campos que escribe [PurchaseFirestoreService.registerPurchase]
/// en la colección de compras (`total_cost`, `items_count`, cuenta, método de pago, etc.).
class PurchaseModel {
  final String id;
  final DateTime date;
  final String description;
  final int itemsCount;
  /// Costo total pagado (suma de costos por línea), en COP.
  final int totalCost;
  final String paymentMethod;
  final String paymentMethodLabel;
  final String financialAccountId;
  final String financialAccountName;
  final String userId;
  final String userName;

  /// Crea la entidad de compra con datos agregados y auditoría.
  PurchaseModel({
    required this.id,
    required this.date,
    required this.description,
    required this.itemsCount,
    required this.totalCost,
    required this.paymentMethod,
    required this.paymentMethodLabel,
    required this.financialAccountId,
    required this.financialAccountName,
    required this.userId,
    required this.userName,
  });

  /// Construye una compra desde un documento de Firestore (mapa que incluye `id`).
  factory PurchaseModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    final dateRaw = data['date'];
    final DateTime date = dateRaw is Timestamp
        ? dateRaw.toDate()
        : DateTime.fromMillisecondsSinceEpoch(0);

    return PurchaseModel(
      id: data['id'] as String? ?? '',
      date: date,
      description: data['description'] as String? ?? '',
      itemsCount: (data['items_count'] as num?)?.toInt() ?? 0,
      totalCost: (data['total_cost'] as num?)?.toInt() ?? 0,
      paymentMethod: data['payment_method'] as String? ?? '',
      paymentMethodLabel: data['payment_method_label'] as String? ?? '',
      financialAccountId: data['financial_account_id'] as String? ?? '',
      financialAccountName: data['financial_account_name'] as String? ?? '',
      userId: data['user_id'] as String? ?? '',
      userName: data['user_name'] as String? ?? '',
    );
  }
}
