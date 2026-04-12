import 'package:cloud_firestore/cloud_firestore.dart';

import 'account_type.dart';
import 'firestore_datetime_field.dart';

/// Cuenta operativa (caja o banco) con saldo en COP.
class FinancialAccountModel {
  final String id;
  final String name;
  final AccountType accountType;
  final int currentBalance;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FinancialAccountModel({
    required this.id,
    required this.name,
    required this.accountType,
    required this.currentBalance,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  /// Construye desde un mapa con `id` y los campos de `financial_accounts`.
  factory FinancialAccountModel.fromMap(Map<String, dynamic> data) {
    final id = data['id'] as String?;
    if (id == null || id.isEmpty) {
      throw ArgumentError('Mapa de cuenta sin id válido');
    }
    return FinancialAccountModel(
      id: id,
      name: data['name'] as String? ?? '',
      accountType: AccountType.fromValue(data['account_type'] as String? ?? 'cash'),
      currentBalance: (data['current_balance'] as num?)?.toInt() ?? 0,
      isActive: data['is_active'] as bool? ?? true,
      createdAt: dateTimeFromFirestoreField(data['created_at']),
      updatedAt: dateTimeFromFirestoreField(data['updated_at']),
    );
  }

  /// Construye desde un documento de `financial_accounts` (el id es el del doc).
  factory FinancialAccountModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Cuenta financiera sin datos: ${doc.id}');
    }
    return FinancialAccountModel.fromMap({...data, 'id': doc.id});
  }

  @override
  String toString() {
    return 'FinancialAccountModel(id: $id, name: $name, accountType: $accountType, currentBalance: $currentBalance, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FinancialAccountModel &&
        other.id == id &&
        other.name == name &&
        other.accountType == accountType &&
        other.currentBalance == currentBalance &&
        other.isActive == isActive &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        accountType.hashCode ^
        currentBalance.hashCode ^
        isActive.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}
