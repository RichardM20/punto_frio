import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

String? _optionalTrimmedString(dynamic value) {
  if (value is! String) return null;
  final t = value.trim();
  return t.isEmpty ? null : t;
}

/// Registro persistido de un ingreso de saldo a cuenta (`account_balance_credits`).
class AccountBalanceCreditRecord {
  AccountBalanceCreditRecord({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.amountCop,
    required this.performedByName,
    required this.note,
    this.createdAt,
    this.accountName,
    this.accountTypeValue,
  });

  final String id;
  final String userId;
  final String accountId;
  final int amountCop;
  final String performedByName;

  /// Motivo del ingreso (obligatorio en negocio).
  final String note;
  final DateTime? createdAt;
  final String? accountName;

  /// Valor Firestore `account_type` (`cash` | `bank`) al momento del movimiento.
  final String? accountTypeValue;

  /// Construye desde un mapa con `id` y los campos de `account_balance_credits`.
  factory AccountBalanceCreditRecord.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de ingreso de saldo sin id válido');
    }
    final userId = data['user_id'] as String? ?? '';
    if (userId.isEmpty) {
      throw ArgumentError('Mapa de ingreso de saldo sin user_id');
    }
    final accountId = data['account_id'] as String? ?? '';
    if (accountId.isEmpty) {
      throw ArgumentError('Mapa de ingreso de saldo sin account_id');
    }
    final name = (data['performed_by_name'] as String? ?? '').trim();
    if (name.isEmpty) {
      throw ArgumentError('Mapa de ingreso de saldo sin performed_by_name');
    }
    final noteRaw = (data['note'] as String? ?? '').trim();
    if (noteRaw.isEmpty) {
      throw ArgumentError('Mapa de ingreso de saldo sin note');
    }
    return AccountBalanceCreditRecord(
      id: id,
      userId: userId,
      accountId: accountId,
      amountCop: (data['amount_cop'] as num?)?.toInt() ?? 0,
      performedByName: name,
      note: noteRaw,
      createdAt: dateTimeFromFirestoreField(data['created_at']),
      accountName: _optionalTrimmedString(data['account_name']),
      accountTypeValue: _optionalTrimmedString(data['account_type']),
    );
  }

  /// Construye desde un documento de `account_balance_credits` (el id es el del doc).
  factory AccountBalanceCreditRecord.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Ingreso de saldo sin datos: ${doc.id}');
    }
    return AccountBalanceCreditRecord.fromMap({...data, 'id': doc.id});
  }
}
