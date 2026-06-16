import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:punto_frio_donde_angel/data/models/financial/cash_shift_status.dart';
import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Turno de caja (`cash_shifts`): apertura, movimientos del período y cierre con arqueo.
class CashShiftModel {
  const CashShiftModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.openedBy,
    required this.openedByName,
    required this.openedAt,
    required this.mainAccountId,
    required this.openingBalances,
    this.closedAt,
    this.expectedClosing = const {},
    this.countedClosing = const {},
    this.variances = const {},
    this.notes,
    this.closedBy,
    this.closedByName,
  });

  final String id;
  final String userId;
  final CashShiftStatus status;
  final String openedBy;
  final String openedByName;
  final DateTime? openedAt;
  final String mainAccountId;

  /// Saldos COP al abrir turno, por `financial_accounts` id.
  final Map<String, int> openingBalances;

  final DateTime? closedAt;
  final Map<String, int> expectedClosing;
  final Map<String, int> countedClosing;
  final Map<String, int> variances;
  final String? notes;
  final String? closedBy;
  final String? closedByName;

  bool get isOpen => status == CashShiftStatus.open;

  factory CashShiftModel.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de turno sin id válido');
    }
    return CashShiftModel(
      id: id,
      userId: data['user_id'] as String? ?? '',
      status: CashShiftStatus.fromValue(data['status'] as String?),
      openedBy: data['opened_by'] as String? ?? '',
      openedByName: data['opened_by_name'] as String? ?? '',
      openedAt: dateTimeFromFirestoreField(data['opened_at']),
      mainAccountId: data['main_account_id'] as String? ?? '',
      openingBalances: copMapFromFirestore(data['opening_balances']),
      closedAt: dateTimeFromFirestoreField(data['closed_at']),
      expectedClosing: copMapFromFirestore(data['expected_closing']),
      countedClosing: copMapFromFirestore(data['counted_closing']),
      variances: copMapFromFirestore(data['variances']),
      notes: (data['notes'] as String?)?.trim(),
      closedBy: data['closed_by'] as String?,
      closedByName: data['closed_by_name'] as String?,
    );
  }

  factory CashShiftModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Turno de caja sin datos: ${doc.id}');
    }
    return CashShiftModel.fromMap({...data, 'id': doc.id});
  }

  /// Parsea mapas `account_id → int COP` desde Firestore.
  static Map<String, int> copMapFromFirestore(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map(
      (key, value) => MapEntry(
        key.toString(),
        (value as num?)?.toInt() ?? 0,
      ),
    );
  }
}
