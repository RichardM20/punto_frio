import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';

/// Deudor de cobra diarios (`loan_borrowers`).
class LoanBorrowerModel {
  LoanBorrowerModel({
    required this.id,
    required this.userId,
    required this.operatorUserId,
    required this.operatorName,
    required this.fullName,
    required this.address,
    required this.phone,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String operatorUserId;
  final String operatorName;
  final String fullName;
  final String address;
  final String phone;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasGeoLocation => latitude != null && longitude != null;

  factory LoanBorrowerModel.fromMap(Map<String, dynamic> m, String id) {
    return LoanBorrowerModel(
      id: (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] as String : id,
      userId: (m['user_id'] as String?) ?? '',
      operatorUserId: (m['operator_user_id'] as String?) ?? '',
      operatorName: (m['operator_name'] as String?)?.trim() ?? '',
      fullName: (m['full_name'] as String?)?.trim() ?? '',
      address: (m['address'] as String?)?.trim() ?? '',
      phone: (m['phone'] as String?)?.trim() ?? '',
      latitude: (m['latitude'] as num?)?.toDouble(),
      longitude: (m['longitude'] as num?)?.toDouble(),
      createdAt:
          dateTimeFromFirestoreField(m['created_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          dateTimeFromFirestoreField(m['updated_at']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
