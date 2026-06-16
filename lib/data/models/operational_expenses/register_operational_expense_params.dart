import 'package:punto_frio_donde_angel/data/models/operational_expenses/operational_expense_category.dart';

/// Parámetros para registrar un gasto operativo (egreso en cuenta).
class RegisterOperationalExpenseParams {
  const RegisterOperationalExpenseParams({
    required this.description,
    required this.amountCop,
    required this.category,
    required this.financialAccountId,
    required this.expenseDate,
    this.otherCategoryNote = '',
    this.shiftId,
  });

  final String description;
  final int amountCop;
  final OperationalExpenseCategory category;
  final String financialAccountId;
  final DateTime expenseDate;

  /// Opcional si [category] es [OperationalExpenseCategory.other] (BR-G13).
  final String otherCategoryNote;

  /// Turno de caja abierto al registrar el gasto.
  final String? shiftId;
}
