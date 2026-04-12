import 'firestore_datetime_field.dart';
import 'payment_split.dart';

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
  final String paymentMethod; // metodo de pago (cash, bank, etc.) — primer tramo / legacy
  final String paymentMethodLabel; // nombre legible del método
  final String financialAccountId; // id de la cuenta financiera — primer tramo / legacy
  final String financialAccountName; // nombre de la cuenta

  /// Desglose persistido en `payment_splits` (1+; reglas de negocio nuevas: máx. 2 al guardar).
  final List<PaymentSplit> paymentSplits;

  /// `single` | `split` si existe en Firestore; se infiere desde [paymentSplits] si no.
  final String paymentMode;

  /// `true` si el documento traía más de dos elementos en `payment_splits` (dato anómalo).
  final bool hasAnomalousPaymentSplits;

  /// `payment_mode == split` pero en el padre solo hay un tramo resumido (p. ej. tramos en subcolección).
  final bool defersPaymentSplitDetail;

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
    required this.paymentSplits,
    required this.paymentMode,
    this.hasAnomalousPaymentSplits = false,
    this.defersPaymentSplitDetail = false,
  });

  /// Construye una venta desde un documento de Firestore serializado.
  factory SaleModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    final totalVal =
        (data['total_final'] as num?)?.toInt() ??
        (data['total'] as num?)?.toInt() ??
        0;
    final rawSplits = data['payment_splits'];
    final rawLen = rawSplits is List ? rawSplits.length : 0;
    final splits = PaymentSplit.listFromFirestoreData(
      data,
      amountFallback: totalVal,
    );
    final first = splits.isNotEmpty ? splits.first : null;
    final inferredMode = splits.length > 1 ? 'split' : 'single';
    final storedMode = data['payment_mode'] as String? ?? inferredMode;
    final defers =
        storedMode == 'split' && splits.length < 2;
    return SaleModel(
      id: data['id'] as String? ?? '',
      date: dateTimeFromFirestoreField(data['date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      description: data['description'] ?? '',
      itemsCount: data['items_count'] ?? 0,
      subtotalBeforeDiscount:
          (data['subtotal_before_discount'] as num?)?.toInt() ??
          (data['total'] as num?)?.toInt() ??
          0,
      discountAmount: (data['discount_amount'] as num?)?.toInt() ?? 0,
      totalFinal: totalVal,
      total: totalVal,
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
      paymentSplits: splits,
      paymentMode: storedMode,
      hasAnomalousPaymentSplits: rawLen > 2,
      defersPaymentSplitDetail: defers,
    );
  }
}
