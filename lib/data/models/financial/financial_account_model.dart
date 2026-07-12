import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Cuenta operativa (caja o banco) con saldo en COP.
class FinancialAccountModel {
  final String id;
  final String name;
  final AccountType accountType;
  final int currentBalance;
  final bool isActive;

  /// Cuenta designada como caja mayor del negocio (máx. una activa; efectivo o banco).
  final bool isCajaMayor;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FinancialAccountModel({
    required this.id,
    required this.name,
    required this.accountType,
    required this.currentBalance,
    required this.isActive,
    this.isCajaMayor = false,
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
      isCajaMayor: data['is_caja_mayor'] as bool? ?? false,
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
    return 'FinancialAccountModel(id: $id, name: $name, accountType: $accountType, currentBalance: $currentBalance, isActive: $isActive, isCajaMayor: $isCajaMayor, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  /// Igualdad por **solo** [id]: el saldo y las fechas cambian con el stream de
  /// Firestore; si [==] incluyera esos campos, [DropdownButton] rompería al no
  /// encontrar el [value] entre los `DropdownMenuItem` tras una actualización.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FinancialAccountModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
