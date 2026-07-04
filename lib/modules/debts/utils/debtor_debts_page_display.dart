import 'package:punto_frio_donde_angel/modules/debts/controllers/debts_controller.dart';

/// Definición de chip de filtro en [DebtorDebtsPage].
class DebtorDebtsFilterChipDef {
  const DebtorDebtsFilterChipDef({
    required this.label,
    required this.value,
  });

  final String label;
  final DebtListFilter value;
}

/// Chips Con saldo / Pagados / Todos en la pantalla por deudor.
const debtorDebtsPageFilters = [
  DebtorDebtsFilterChipDef(label: 'Con saldo', value: DebtListFilter.open),
  DebtorDebtsFilterChipDef(label: 'Pagados', value: DebtListFilter.paid),
  DebtorDebtsFilterChipDef(label: 'Todos', value: DebtListFilter.all),
];

/// Título de sección según el filtro activo en [DebtorDebtsPage].
String debtorDebtsSectionTitle(DebtListFilter filter) {
  switch (filter) {
    case DebtListFilter.open:
      return 'Cuentas por cobrar con saldo';
    case DebtListFilter.paid:
      return 'Cuentas por cobrar pagadas';
    case DebtListFilter.all:
      return 'Todas las cuentas por cobrar';
  }
}

/// Mensaje de lista vacía según el filtro activo en [DebtorDebtsPage].
String debtorDebtsEmptyMessage(DebtListFilter filter) {
  switch (filter) {
    case DebtListFilter.open:
      return 'Ninguna cuenta por cobrar con saldo.';
    case DebtListFilter.paid:
      return 'Ninguna cuenta por cobrar pagada.';
    case DebtListFilter.all:
      return 'Sin resultados.';
  }
}
