import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Deudor (fiador) persistido en [collectionNameDebtors].
class DebtorModel {
  /// Crea el modelo con todos los campos de lectura.
  DebtorModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Id del documento (también persistido en el payload como `id`).
  final String id;
  final String userId;
  final String name;
  final String phone;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Construye desde mapa Firestore + [id] del path.
  factory DebtorModel.fromMap(Map<String, dynamic> m, String id) {
    return DebtorModel(
      id: (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] as String : id,
      userId: (m['user_id'] as String?) ?? '',
      name: (m['name'] as String?)?.trim() ?? '',
      phone: (m['phone'] as String?)?.trim() ?? '',
      createdAt:
          dateTimeFromFirestoreField(m['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          dateTimeFromFirestoreField(m['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
