import 'create_debt_line_input.dart';

/// Parámetros para crear una deuda y descontar inventario en una transacción.
class CreateDebtParams {
  /// Crea el DTO de alta de deuda.
  CreateDebtParams({
    required this.userId,
    required this.userName,
    required this.debtorId,
    required this.debtorName,
    required this.lines,
  });

  final String userId;
  final String userName;
  final String debtorId;
  final String debtorName;
  final List<CreateDebtLineInput> lines;
}
