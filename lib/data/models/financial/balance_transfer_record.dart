import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

String? _optionalTrimmedString(dynamic value) {
  if (value is! String) return null;
  final t = value.trim();
  return t.isEmpty ? null : t;
}

/// Registro persistido de una transferencia de saldo entre cuentas (`balance_transfers`).
class BalanceTransferRecord {
  BalanceTransferRecord({
    required this.id,
    required this.userId,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amountCop,
    required this.performedByName,
    this.createdAt,
    this.note,
    this.fromAccountName,
    this.toAccountName,
  });

  final String id;
  final String userId;
  final String fromAccountId;
  final String toAccountId;
  final int amountCop;
  final String performedByName;
  final DateTime? createdAt;
  final String? note;
  final String? fromAccountName;
  final String? toAccountName;

  /// Construye desde un mapa con `id` y los campos de `balance_transfers`.
  factory BalanceTransferRecord.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de transferencia sin id válido');
    }
    final userId = data['user_id'] as String? ?? '';
    if (userId.isEmpty) {
      throw ArgumentError('Mapa de transferencia sin user_id');
    }
    final fromId = data['from_account_id'] as String? ?? '';
    final toId = data['to_account_id'] as String? ?? '';
    if (fromId.isEmpty || toId.isEmpty) {
      throw ArgumentError('Mapa de transferencia sin from_account_id o to_account_id');
    }
    final name = (data['performed_by_name'] as String? ?? '').trim();
    if (name.isEmpty) {
      throw ArgumentError('Mapa de transferencia sin performed_by_name');
    }
    return BalanceTransferRecord(
      id: id,
      userId: userId,
      fromAccountId: fromId,
      toAccountId: toId,
      amountCop: (data['amount_cop'] as num?)?.toInt() ?? 0,
      performedByName: name,
      createdAt: dateTimeFromFirestoreField(data['created_at']),
      note: _optionalTrimmedString(data['note']),
      fromAccountName: _optionalTrimmedString(data['from_account_name']),
      toAccountName: _optionalTrimmedString(data['to_account_name']),
    );
  }

  /// Construye desde un documento de `balance_transfers` (el id es el del doc).
  factory BalanceTransferRecord.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Transferencia sin datos: ${doc.id}');
    }
    return BalanceTransferRecord.fromMap({...data, 'id': doc.id});
  }

  @override
  String toString() {
    return 'BalanceTransferRecord(id: $id, from: $fromAccountId, to: $toAccountId, '
        'amountCop: $amountCop, performedBy: $performedByName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BalanceTransferRecord &&
        other.id == id &&
        other.userId == userId &&
        other.fromAccountId == fromAccountId &&
        other.toAccountId == toAccountId &&
        other.amountCop == amountCop &&
        other.performedByName == performedByName &&
        other.createdAt == createdAt &&
        other.note == note &&
        other.fromAccountName == fromAccountName &&
        other.toAccountName == toAccountName;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        fromAccountId.hashCode ^
        toAccountId.hashCode ^
        amountCop.hashCode ^
        performedByName.hashCode ^
        createdAt.hashCode ^
        note.hashCode ^
        fromAccountName.hashCode ^
        toAccountName.hashCode;
  }
}
