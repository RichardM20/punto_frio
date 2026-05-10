import 'package:punto_frio_donde_angel/data/models/debt/create_debt_line_input.dart';

/// Parámetros para crear una deuda y descontar inventario en una transacción.
class CreateDebtParams {
  /// Crea el DTO de alta de deuda.
  CreateDebtParams({
    required this.debtorId,
    required this.debtorName,
    required this.lines,
  });

  final String debtorId;
  final String debtorName;
  final List<CreateDebtLineInput> lines;
}
