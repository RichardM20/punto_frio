import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

final _debtorListFilters = [
  _DebtorFilterChipDef(label: 'Con saldo', value: DebtListFilter.open),
  _DebtorFilterChipDef(label: 'Pagados', value: DebtListFilter.paid),
  _DebtorFilterChipDef(label: 'Todos', value: DebtListFilter.all),
];

class _DebtorFilterChipDef {
  const _DebtorFilterChipDef({required this.label, required this.value});
  final String label;
  final DebtListFilter value;
}

/// Lista los documentos de fiado de un deudor; filtro **Con saldo / Pagados / Todos** solo aquí.
class DebtorDebtsPage extends StatefulWidget {
  const DebtorDebtsPage({super.key});

  @override
  State<DebtorDebtsPage> createState() => _DebtorDebtsPageState();
}

class _DebtorDebtsPageState extends State<DebtorDebtsPage> {
  /// Por defecto solo fiados con saldo (al entrar); [Obx] debe depender de este Rx.
  late final Rx<DebtListFilter> _filterRx;

  /// Id del deudor al **primer** montaje de la ruta.
  ///
  /// No usar `Get.parameters['debtorId']` en cada build: al volver del detalle del
  /// fiado Get puede no exponer ya los parámetros de esta ruta y el filtro `where`
  /// devuelve lista vacía (pantalla en blanco / «No hay fiados»).
  late final String _debtorId;

  @override
  void initState() {
    super.initState();
    _debtorId = Get.parameters['debtorId'] ?? '';
    _filterRx = DebtListFilter.open.obs;
  }

  /// Si «Con saldo» ya no muestra nada pero hay fiados (p. ej. acabas de pagar),
  /// pasa a **Todos** para que no parezca que desaparecieron los documentos.
  void _relaxFilterIfNothingOpen(List<DebtModel> allForDebtor) {
    if (_filterRx.value != DebtListFilter.open) return;
    final anyOpen = allForDebtor.any((d) => d.status == DebtStatus.open);
    if (anyOpen || allForDebtor.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_filterRx.value != DebtListFilter.open) return;
      _filterRx.value = DebtListFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final debtsController = Get.find<DebtsController>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final debts = debtsController.debtList
              .where((d) => d.debtorId == _debtorId)
              .toList();
          final name = debts.isNotEmpty
              ? debts.first.debtorName
              : 'Fiados del deudor';
          return Text(name);
        }),
      ),
      body: ResponsivePageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Obx(() {
            // Leer el Rx aquí (no solo en itemBuilder): si no, GetX no registra
            // observables y lanza «improper use of Obx».
            final selectedFilter = _filterRx.value;
            return SizedBox(
              height: 55,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
                itemBuilder: (context, index) {
                  final def = _debtorListFilters[index];
                  final isSelected = selectedFilter == def.value;
                  return GestureDetector(
                    onTap: () => _filterRx.value = def.value,
                    child: AnimatedContainer(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      alignment: Alignment.center,
                      duration: const Duration(milliseconds: 450),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: AppDesignColors.divider,
                          width: 1,
                        ),
                        color: isSelected
                            ? AppDesignColors.primary
                            : AppDesignColors.borderSubtle,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppDesignColors.borderChip,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        def.label,
                        style: AppDesignTextStyles.semiboldInter14(
                          isSelected
                              ? AppDesignColors.onPrimary
                              : AppDesignColors.onSurface,
                        ),
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemCount: _debtorListFilters.length,
              ),
            );
          }),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
            child: Obx(() {
              final all = debtsController.debtList
                  .where((d) => d.debtorId == _debtorId)
                  .toList();
              final pending = all
                  .where((d) => d.status == DebtStatus.open)
                  .fold<int>(0, (s, d) => s + d.remainingAmountCop);
              return Material(
                color: AppDesignColors.surfaceContainerLow,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppDesignColors.divider),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        color: AppDesignColors.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saldo pendiente de este deudor',
                              style: AppDesignTextStyles.regularInter13(
                                AppDesignColors.onSurfaceMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pending.toCOP,
                              style: AppDesignTextStyles.boldInter18(
                                AppDesignColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
            child: Obx(
              () => Text(
                _sectionTitle(_filterRx.value),
                style: AppDesignTextStyles.regularInter16(
                  AppDesignColors.onSurface,
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final filter = _filterRx.value;
              final all = debtsController.debtList
                  .where((d) => d.debtorId == _debtorId)
                  .toList();
              _relaxFilterIfNothingOpen(all);
              final filtered = debtsFilteredByStatus(all, filter)
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
              if (all.isEmpty) {
                return const Center(
                  child: Text('No hay fiados para este deudor.'),
                );
              }
              if (filtered.isEmpty) {
                return Center(child: Text(_emptyMessage(filter)));
              }
              return ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final debt = filtered[i];
                  return DebtListItemCard(
                    debt: debt,
                    onTap: () =>
                        Get.toNamed<void>(Routes.debtDetailPath(debt.id)),
                  );
                },
              );
            }),
          ),
        ],
        ),
      ),
    );
  }
}

String _sectionTitle(DebtListFilter f) {
  switch (f) {
    case DebtListFilter.open:
      return 'Fiados con saldo';
    case DebtListFilter.paid:
      return 'Fiados pagados';
    case DebtListFilter.all:
      return 'Todos los fiados';
  }
}

String _emptyMessage(DebtListFilter f) {
  switch (f) {
    case DebtListFilter.open:
      return 'Ningún fiado con saldo.';
    case DebtListFilter.paid:
      return 'Ningún fiado pagado.';
    case DebtListFilter.all:
      return 'Sin resultados.';
  }
}
