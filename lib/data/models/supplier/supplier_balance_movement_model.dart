import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_movement_type.dart';

/// Movimiento de saldo con proveedor: pago (egreso en cuenta) o deuda reconocida.
class SupplierBalanceMovementModel {
  /// Construye el movimiento.
  SupplierBalanceMovementModel({
    required this.id,
    required this.userId,
    required this.supplierId,
    required this.supplierName,
    required this.movementType,
    required this.amountCop,
    required this.note,
    this.financialAccountId = '',
    this.financialAccountName = '',
    required this.movementDate,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String supplierId;
  final String supplierName;
  final SupplierMovementType movementType;
  final int amountCop;
  final String note;
  final String financialAccountId;
  final String financialAccountName;
  final DateTime movementDate;
  final DateTime createdAt;

  /// Convierte un mapa Firestore al modelo tipado.
  factory SupplierBalanceMovementModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    return SupplierBalanceMovementModel(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? map['id'] as String
          : id,
      userId: (map['user_id'] as String?) ?? '',
      supplierId: (map['supplier_id'] as String?) ?? '',
      supplierName: (map['supplier_name'] as String?) ?? '',
      movementType: SupplierMovementType.fromString(
        map['movement_type'] as String?,
      ),
      amountCop: (map['amount_cop'] as num?)?.toInt() ?? 0,
      note: (map['note'] as String?) ?? '',
      financialAccountId:
          (map['financial_account_id'] as String?)?.trim() ?? '',
      financialAccountName:
          (map['financial_account_name'] as String?)?.trim() ?? '',
      movementDate:
          dateTimeFromFirestoreField(map['movement_date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      createdAt:
          dateTimeFromFirestoreField(map['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
