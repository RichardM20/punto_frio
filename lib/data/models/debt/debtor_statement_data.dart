import 'package:punto_frio_donde_angel/data/models/debt/debt_line_model.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_model.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_payment_model.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debtor_model.dart';

/// Una deuda abierta con líneas y abonos para export PDF.
class DebtStatementSection {
  const DebtStatementSection({
    required this.debt,
    required this.lines,
    required this.payments,
  });

  final DebtModel debt;
  final List<DebtLineModel> lines;
  final List<DebtPaymentModel> payments;
}

/// Agregado de estado de cuenta (fiados abiertos de un deudor).
class DebtorStatementData {
  DebtorStatementData({
    required this.debtor,
    required this.sections,
    required this.generatedAt,
    this.businessDisplayName = '',
  })  : totalRemainingCop = sections.fold<int>(
          0,
          (s, e) => s + e.debt.remainingAmountCop,
        ),
        totalDebtCop = sections.fold<int>(
          0,
          (s, e) => s + e.debt.totalAmountCop,
        ),
        totalPaidCop = sections.fold<int>(
          0,
          (s, e) => s + e.debt.paidAmountCop,
        );

  final DebtorModel? debtor;
  final List<DebtStatementSection> sections;
  final DateTime generatedAt;
  final String businessDisplayName;

  final int totalRemainingCop;
  final int totalDebtCop;
  final int totalPaidCop;

  /// Nombre para encabezado PDF (deudor o fallback del primer fiado).
  String get debtorDisplayName {
    final fromDebtor = debtor?.name.trim() ?? '';
    if (fromDebtor.isNotEmpty) return fromDebtor;
    if (sections.isEmpty) return 'Deudor';
    return sections.first.debt.debtorName.trim().isNotEmpty
        ? sections.first.debt.debtorName
        : 'Deudor';
  }
}
