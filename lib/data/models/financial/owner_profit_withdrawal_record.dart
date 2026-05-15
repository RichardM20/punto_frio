import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Retiro de ganancia del dueño (`owner_profit_withdrawals`).
class OwnerProfitWithdrawalRecord {
  const OwnerProfitWithdrawalRecord({
    required this.id,
    required this.userId,
    required this.calendarMonthKey,
    required this.amountCop,
    required this.financialAccountId,
    required this.financialAccountName,
    required this.performedByName,
    required this.suggestedAmountCop,
    this.createdAt,
    this.note,
  });

  final String id;
  final String userId;
  final String calendarMonthKey;
  final int amountCop;
  final String financialAccountId;
  final String financialAccountName;
  final String performedByName;
  final int suggestedAmountCop;
  final DateTime? createdAt;
  final String? note;

  factory OwnerProfitWithdrawalRecord.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de retiro sin id válido');
    }
    final userId = data['user_id'] as String? ?? '';
    if (userId.isEmpty) {
      throw ArgumentError('Mapa de retiro sin user_id');
    }
    final monthKey = data['calendar_month_key'] as String? ?? '';
    if (monthKey.isEmpty) {
      throw ArgumentError('Mapa de retiro sin calendar_month_key');
    }
    final name = (data['performed_by_name'] as String? ?? '').trim();
    if (name.isEmpty) {
      throw ArgumentError('Mapa de retiro sin performed_by_name');
    }
    final noteRaw = data['note'] as String?;
    final noteTrimmed = noteRaw?.trim();
    return OwnerProfitWithdrawalRecord(
      id: id,
      userId: userId,
      calendarMonthKey: monthKey,
      amountCop: (data['amount_cop'] as num?)?.toInt() ?? 0,
      financialAccountId: data['financial_account_id'] as String? ?? '',
      financialAccountName: (data['financial_account_name'] as String?)?.trim() ?? '',
      performedByName: name,
      suggestedAmountCop: (data['suggested_amount_cop'] as num?)?.toInt() ?? 0,
      createdAt: dateTimeFromFirestoreField(data['created_at']),
      note: noteTrimmed == null || noteTrimmed.isEmpty ? null : noteTrimmed,
    );
  }
}
