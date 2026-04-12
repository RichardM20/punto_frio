import 'firestore_datetime_field.dart';
import 'payment_split.dart';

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

  /// Desglose en `payment_splits` (lectura; al guardar máx. 2 tramos).
  final List<PaymentSplit> paymentSplits;
  final String paymentMode;
  final bool hasAnomalousPaymentSplits;

  /// Pago mixto sin lista completa en el padre (tramos en subcolección).
  final bool defersPaymentSplitDetail;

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
    required this.paymentSplits,
    required this.paymentMode,
    this.hasAnomalousPaymentSplits = false,
    this.defersPaymentSplitDetail = false,
  });

  /// Construye una compra desde un documento de Firestore (mapa que incluye `id`).
  factory PurchaseModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    final date = dateTimeFromFirestoreField(data['date']) ??
        DateTime.fromMillisecondsSinceEpoch(0);

    final totalCost = (data['total_cost'] as num?)?.toInt() ?? 0;
    final rawSplits = data['payment_splits'];
    final rawLen = rawSplits is List ? rawSplits.length : 0;
    final splits = PaymentSplit.listFromFirestoreData(
      data,
      amountFallback: totalCost,
    );
    final first = splits.isNotEmpty ? splits.first : null;
    final inferredMode = splits.length > 1 ? 'split' : 'single';
    final storedMode = data['payment_mode'] as String? ?? inferredMode;
    final defers =
        storedMode == 'split' && splits.length < 2;

    return PurchaseModel(
      id: data['id'] as String? ?? '',
      date: date,
      description: data['description'] as String? ?? '',
      itemsCount: (data['items_count'] as num?)?.toInt() ?? 0,
      totalCost: totalCost,
      paymentMethod: first?.paymentMethod ?? data['payment_method'] as String? ?? '',
      paymentMethodLabel:
          first?.paymentMethodLabel ??
          data['payment_method_label'] as String? ??
          '',
      financialAccountId:
          first?.financialAccountId ?? data['financial_account_id'] as String? ?? '',
      financialAccountName:
          first?.financialAccountName ??
          data['financial_account_name'] as String? ??
          '',
      userId: data['user_id'] as String? ?? '',
      userName: data['user_name'] as String? ?? '',
      paymentSplits: splits,
      paymentMode: storedMode,
      hasAnomalousPaymentSplits: rawLen > 2,
      defersPaymentSplitDetail: defers,
    );
  }
}
