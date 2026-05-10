import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Ficha de proveedor (contacto + [outstandingDebtCop]); movimientos en subcolección.
class SupplierModel {
  /// Construye el proveedor.
  SupplierModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    this.outstandingDebtCop = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final String phone;
  final String email;

  /// Saldo reconocido por pagar al proveedor (deudas menos pagos; no negativo).
  final int outstandingDebtCop;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Convierte un mapa Firestore al modelo de proveedor.
  factory SupplierModel.fromMap(Map<String, dynamic> map, String id) {
    return SupplierModel(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? map['id'] as String
          : id,
      userId: (map['user_id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      outstandingDebtCop: (map['outstanding_debt_cop'] as num?)?.toInt() ?? 0,
      createdAt:
          dateTimeFromFirestoreField(map['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          dateTimeFromFirestoreField(map['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  SupplierModel copyWith({int? outstandingDebtCop}) {
    return SupplierModel(
      id: id,
      userId: userId,
      name: name,
      phone: phone,
      email: email,
      outstandingDebtCop: outstandingDebtCop ?? this.outstandingDebtCop,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
