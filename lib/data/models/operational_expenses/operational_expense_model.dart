import 'package:punto_frio_donde_angel/data/models/general/firestore_datetime_field.dart';
import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_category.dart';

/// Documento de gasto operativo en Firestore (`operational_expenses`).
class OperationalExpenseModel {
  const OperationalExpenseModel({
    required this.id,
    required this.userId,
    required this.description,
    required this.amountCop,
    required this.category,
    required this.otherCategoryNote,
    required this.expenseDate,
    required this.financialAccountId,
    required this.financialAccountName,
    required this.createdAt,
    required this.status,
  });

  final String id;
  final String userId;
  final String description;
  final int amountCop;
  final OperationalExpenseCategory category;
  final String otherCategoryNote;
  final DateTime expenseDate;
  final String financialAccountId;
  final String financialAccountName;
  final DateTime? createdAt;
  final String status;

  factory OperationalExpenseModel.fromMap(Map<String, dynamic> map, String id) {
    return OperationalExpenseModel(
      id: id,
      userId: (map['user_id'] as String?) ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      amountCop: (map['amount_cop'] as num?)?.toInt() ?? 0,
      category: OperationalExpenseCategory.fromFirestoreValue(
        map['category'] as String?,
      ),
      otherCategoryNote: (map['other_category_note'] as String?)?.trim() ?? '',
      expenseDate: dateTimeFromFirestoreField(map['expense_date']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      financialAccountId: (map['financial_account_id'] as String?) ?? '',
      financialAccountName:
          (map['financial_account_name'] as String?)?.trim() ?? '',
      createdAt: dateTimeFromFirestoreField(map['created_at']),
      status: (map['status'] as String?) ?? 'active',
    );
  }
}
