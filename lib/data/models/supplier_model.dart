import 'firestore_datetime_field.dart';

/// Ficha de proveedor (contacto); los pagos se listan en subcolección de movimientos.
class SupplierModel {
  /// Construye el proveedor.
  SupplierModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final String phone;
  final String email;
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
      createdAt:
          dateTimeFromFirestoreField(map['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          dateTimeFromFirestoreField(map['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
