import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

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

  /// `single` | `split` si existe en Firestore; se infiere desde [paymentSplits] si no.
  final String paymentMode;

  /// `true` si el documento traía más de dos elementos en `payment_splits` (dato anómalo).
  final bool hasAnomalousPaymentSplits;

  /// `payment_mode == split` pero en el padre solo hay un tramo resumido (p. ej. tramos en subcolección).
  final bool defersPaymentSplitDetail;

  /// Nombre de quien registró la venta (`user_name` en Firestore).
  final String userName;

  /// Tramos resumidos en el documento padre (legacy o primer tramo); vacío si solo subcolección.
  final List<PaymentSplit> parentPaymentSplits;

  /// Costo de mercancía al registrar la venta (COP). `null` = documento legacy sin campo.
  final int? totalCostCop;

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
    required this.paymentMode,
    this.hasAnomalousPaymentSplits = false,
    this.defersPaymentSplitDetail = false,
    this.userName = '',
    this.parentPaymentSplits = const [],
    this.totalCostCop,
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
    final inferredMode = splits.length > 1 ? 'split' : 'single';
    final storedMode = data['payment_mode'] as String? ?? inferredMode;
    final defers = storedMode == 'split' && splits.length < 2;
    return SaleModel(
      id: data['id'] as String? ?? '',
      date:
          dateTimeFromFirestoreField(data['date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      description: data['description'] ?? '',
      itemsCount: (data['items_count'] as num?)?.toInt() ?? 0,
      subtotalBeforeDiscount:
          (data['subtotal_before_discount'] as num?)?.toInt() ??
          (data['total'] as num?)?.toInt() ??
          0,
      discountAmount: (data['discount_amount'] as num?)?.toInt() ?? 0,
      totalFinal: totalVal,
      total: totalVal,
      paymentMode: storedMode,
      hasAnomalousPaymentSplits: rawLen > 2,
      defersPaymentSplitDetail: defers,
      userName: (data['user_name'] as String? ?? '').trim(),
      parentPaymentSplits: splits,
      totalCostCop: data.containsKey('total_cost_cop')
          ? (data['total_cost_cop'] as num?)?.toInt() ?? 0
          : null,
    );
  }
}
