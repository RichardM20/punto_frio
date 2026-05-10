import 'package:punto_frio_donde_angel/data/models/debt/debt_model.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debt_status.dart';

/// Agrupa documentos [DebtModel] por [debtorId] para el listado principal.
///
/// Cada deudor aparece **una sola fila**; al tocar se abre el detalle con **todas** sus deudas.
class DebtorDebtGroup {
  /// Constructor.
  const DebtorDebtGroup({
    required this.debtorId,
    required this.debtorName,
    required this.openDebt,
    required this.totalOpenRemainingCop,
    required this.representativeDebt,
    required this.closedDebtCount,
    required this.openDebtCount,
  });

  final String debtorId;
  final String debtorName;

  /// Fiado abierto más reciente del grupo (referencia).
  final DebtModel? openDebt;

  /// Suma de [DebtModel.remainingAmountCop] de **todos** los fiados `open` del deudor en el conjunto.
  final int totalOpenRemainingCop;

  /// Deuda más reciente del grupo (por [DebtModel.createdAt]).
  final DebtModel representativeDebt;

  /// Cantidad de documentos con estado `paid` en el grupo.
  final int closedDebtCount;

  /// Cantidad de documentos `open` en el grupo.
  final int openDebtCount;

  /// Monto mostrado a la derecha: **total adeudado** (suma de saldos abiertos); si no hay abiertos en el filtro, total del representativo (p. ej. vista solo pagados).
  int get trailingAmountCop => totalOpenRemainingCop > 0
      ? totalOpenRemainingCop
      : representativeDebt.totalAmountCop;

  /// Fecha bajo el monto: fiado abierto más reciente, o el representativo.
  DateTime get trailingDate =>
      openDebt?.createdAt ?? representativeDebt.createdAt;

  static List<DebtorDebtGroup> fromDebts(List<DebtModel> debts) {
    final map = <String, List<DebtModel>>{};
    for (final d in debts) {
      map.putIfAbsent(d.debtorId, () => []).add(d);
    }
    final out = <DebtorDebtGroup>[];
    for (final e in map.entries) {
      final list = List<DebtModel>.from(e.value)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final opens = list.where((x) => x.status == DebtStatus.open).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final open = opens.isEmpty ? null : opens.first;
      final openRemainingSum = opens.fold<int>(
        0,
        (sum, d) => sum + d.remainingAmountCop,
      );
      final closedCount =
          list.where((x) => x.status == DebtStatus.paid).length;
      out.add(
        DebtorDebtGroup(
          debtorId: e.key,
          debtorName: list.first.debtorName,
          openDebt: open,
          totalOpenRemainingCop: openRemainingSum,
          representativeDebt: list.first,
          closedDebtCount: closedCount,
          openDebtCount: opens.length,
        ),
      );
    }
    out.sort((a, b) {
      final ao = a.openDebt != null;
      final bo = b.openDebt != null;
      if (ao != bo) {
        return ao ? -1 : 1;
      }
      return a.debtorName.toLowerCase().compareTo(b.debtorName.toLowerCase());
    });
    return out;
  }
}
