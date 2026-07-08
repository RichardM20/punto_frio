import 'package:punto_frio_donde_angel/data/models/debt/debt_status.dart';
import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Cabecera de deuda en [collectionNameDebts].
class DebtModel {
  /// Crea el modelo de cabecera.
  DebtModel({
    required this.id,
    required this.userId,
    required this.debtorId,
    required this.debtorName,
    required this.status,
    required this.totalAmountCop,
    required this.paidAmountCop,
    required this.remainingAmountCop,
    required this.createdAt,
    required this.closedAt,
    required this.saleId,
    required this.lineDocumentIds,
    required this.paymentDocumentIds,
    required this.linesCount,
    this.totalCostCop = 0,
  });

  final String id;
  final String userId;
  final String debtorId;
  final String debtorName;
  final DebtStatus status;
  final int totalAmountCop;
  final int paidAmountCop;
  final int remainingAmountCop;
  final DateTime createdAt;
  final DateTime? closedAt;
  final String? saleId;
  final List<String> lineDocumentIds;
  final List<String> paymentDocumentIds;
  final int linesCount;

  /// CMV congelado al crear o ampliar el fiado (COP).
  final int totalCostCop;

  /// Mapa Firestore + [id] del path.
  ///
  /// Si el mapa trae `id` no vacío se usa; si no, se usa [id] (p. ej. id del path del doc).
  factory DebtModel.fromMap(Map<String, dynamic> m, String id) {
    final lineIds = m['line_document_ids'];
    final payIds = m['payment_document_ids'];
    return DebtModel(
      id: (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] as String : id,
      userId: (m['user_id'] as String?) ?? '',
      debtorId: (m['debtor_id'] as String?) ?? '',
      debtorName: (m['debtor_name'] as String?) ?? '',
      status: DebtStatus.fromString(m['status'] as String?),
      totalAmountCop: (m['total_amount_cop'] as num?)?.toInt() ?? 0,
      paidAmountCop: (m['paid_amount_cop'] as num?)?.toInt() ?? 0,
      remainingAmountCop: (m['remaining_amount_cop'] as num?)?.toInt() ?? 0,
      createdAt:
          dateTimeFromFirestoreField(m['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      closedAt: dateTimeFromFirestoreField(m['closed_at']),
      saleId: (m['sale_id'] as String?)?.trim(),
      lineDocumentIds: lineIds is List
          ? lineIds.map((e) => e.toString()).toList()
          : const [],
      paymentDocumentIds: payIds is List
          ? payIds.map((e) => e.toString()).toList()
          : const [],
      linesCount: (m['lines_count'] as num?)?.toInt() ?? 0,
      totalCostCop: (m['total_cost_cop'] as num?)?.toInt() ?? 0,
    );
  }
}
