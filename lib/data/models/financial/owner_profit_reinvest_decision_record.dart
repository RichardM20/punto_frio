import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Decisión de reinvertir ganancia del dueño (`owner_profit_reinvest_decisions`).
class OwnerProfitReinvestDecisionRecord {
  const OwnerProfitReinvestDecisionRecord({
    required this.id,
    required this.userId,
    required this.calendarMonthKey,
    required this.performedByName,
    required this.suggestedAmountCop,
    this.createdAt,
    this.note,
  });

  final String id;
  final String userId;
  final String calendarMonthKey;
  final String performedByName;
  final int suggestedAmountCop;
  final DateTime? createdAt;
  final String? note;

  factory OwnerProfitReinvestDecisionRecord.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de reinversión sin id válido');
    }
    final userId = data['user_id'] as String? ?? '';
    if (userId.isEmpty) {
      throw ArgumentError('Mapa de reinversión sin user_id');
    }
    final monthKey = data['calendar_month_key'] as String? ?? '';
    if (monthKey.isEmpty) {
      throw ArgumentError('Mapa de reinversión sin calendar_month_key');
    }
    final name = (data['performed_by_name'] as String? ?? '').trim();
    if (name.isEmpty) {
      throw ArgumentError('Mapa de reinversión sin performed_by_name');
    }
    final noteRaw = data['note'] as String?;
    final noteTrimmed = noteRaw?.trim();
    return OwnerProfitReinvestDecisionRecord(
      id: id,
      userId: userId,
      calendarMonthKey: monthKey,
      performedByName: name,
      suggestedAmountCop: (data['suggested_amount_cop'] as num?)?.toInt() ?? 0,
      createdAt: dateTimeFromFirestoreField(data['created_at']),
      note: noteTrimmed == null || noteTrimmed.isEmpty ? null : noteTrimmed,
    );
  }
}
