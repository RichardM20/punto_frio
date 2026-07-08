import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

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
  final String userId;
  final String userName;

  /// Desglose en `payment_splits` (lectura; al guardar máx. 2 tramos).
  final String paymentMode;
  final bool hasAnomalousPaymentSplits;

  /// Pago mixto sin lista completa en el padre (tramos en subcolección).
  final bool defersPaymentSplitDetail;

  /// Proveedor asociado (ausente en registros legacy).
  final String? supplierId;

  /// Nombre denormalizado del proveedor.
  final String? supplierName;

  /// Crea la entidad de compra con datos agregados y auditoría.
  PurchaseModel({
    required this.id,
    required this.date,
    required this.description,
    required this.itemsCount,
    required this.totalCost,
    required this.userId,
    required this.userName,
    required this.paymentMode,
    this.hasAnomalousPaymentSplits = false,
    this.defersPaymentSplitDetail = false,
    this.supplierId,
    this.supplierName,
  });

  /// Construye una compra desde un documento de Firestore (mapa que incluye `id`).
  factory PurchaseModel.fromFirestore(Map<String, dynamic> doc) {
    final data = doc;
    final date =
        dateTimeFromFirestoreField(data['date']) ??
        DateTime.fromMillisecondsSinceEpoch(0);

    final totalCost = (data['total_cost'] as num?)?.toInt() ?? 0;
    final rawSplits = data['payment_splits'];
    final rawLen = rawSplits is List ? rawSplits.length : 0;
    final splits = PaymentSplit.listFromFirestoreData(
      data,
      amountFallback: totalCost,
    );
    final inferredMode = splits.length > 1 ? 'split' : 'single';
    final storedMode = data['payment_mode'] as String? ?? inferredMode;
    final defers = storedMode == 'split' && splits.length < 2;

    return PurchaseModel(
      id: data['id'] as String? ?? '',
      date: date,
      description: data['description'] as String? ?? '',
      itemsCount: (data['items_count'] as num?)?.toInt() ?? 0,
      totalCost: totalCost,
      userId: data['user_id'] as String? ?? '',
      userName: data['user_name'] as String? ?? '',
      paymentMode: storedMode,
      hasAnomalousPaymentSplits: rawLen > 2,
      defersPaymentSplitDetail: defers,
      supplierId: data['supplier_id'] as String?,
      supplierName: data['supplier_name'] as String?,
    );
  }
}
