import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/modules/debts/debts.dart';

/// Selector de deudor con buscador custom (mismo patrón que ventas) y alta rápida.
class CreateDebtDebtorBlock extends GetView<CreateDebtController> {
  const CreateDebtDebtorBlock({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CreateDebtSectionTitle(
          title: 'Deudor',
          subtitle: 'Selecciona el cliente que solicita el crédito',
          uppercaseTitle: true,
        ),
        const SizedBox(height: 12),
        Obx(() {
          final debtors = controller.debtors;
          if (debtors.isEmpty) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 10,
              children: [
                Expanded(
                  child: SizedBox(
                    height: kSearchAutocompleteDropfieldHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppDesignColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppDesignColors.outlineVariant,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'No hay deudores. Pulsa + para crear el primero.',
                            style: AppDesignTextStyles.regularInter14(
                              AppDesignColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SearchDropfieldCompanionButton(
                  icon: Icons.person_add_outlined,
                  tooltip: 'Nuevo deudor',
                  iconSize: 22,
                  onPressed: showCreateDebtNewDebtorDialog,
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                spacing: 10,
                children: [
                  Expanded(
                    child: CreateDebtDebtorSearchDropfield(
                      key: ValueKey(controller.debtorSearchFieldEpoch.value),
                      textEditingController: controller.debtorSearchController,
                      debtors: debtors.toList(),
                      onQueryChanged: controller.updateDebtorSearchQuery,
                      onSearchReset: controller.resetDebtorSearch,
                      onDebtorSelected: controller.selectDebtor,
                    ),
                  ),
                  SearchDropfieldCompanionButton(
                    icon: Icons.person_add_outlined,
                    tooltip: 'Nuevo deudor',
                    iconSize: 22,
                    onPressed: showCreateDebtNewDebtorDialog,
                  ),
                ],
              ),
              Obx(() {
                final query = controller.debtorSearchQuery.value;
                if (query.isEmpty) return const SizedBox.shrink();

                final matches = debtorsForAutocompleteOptions(
                  debtors: debtors,
                  query: query,
                );
                if (matches.isNotEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    'Sin coincidencias',
                    style: AppDesignTextStyles.regularInter12(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                );
              }),
            ],
          );
        }),
        Obx(() {
          final id = controller.selectedDebtorId.value.trim();
          if (id.isEmpty) return const SizedBox.shrink();

          final debtor = controller.debtorById(id);
          if (debtor == null) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _SelectedDebtorCard(
              debtor: debtor,
              onClear: controller.clearSelectedDebtor,
            ),
          );
        }),
      ],
    );
  }
}

class _SelectedDebtorCard extends StatelessWidget {
  const _SelectedDebtorCard({
    required this.debtor,
    required this.onClear,
  });

  final DebtorModel debtor;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final phone = debtor.phone.trim();
    final initial = debtor.name.trim().isNotEmpty
        ? debtor.name.trim().characters.first.toUpperCase()
        : '?';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppDesignColors.primaryExtraLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.primary.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppDesignColors.primary,
              foregroundColor: AppDesignColors.onPrimary,
              child: Text(
                initial,
                style: AppDesignTextStyles.boldInter14(
                  AppDesignColors.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debtor.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTextStyles.semiboldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      phone,
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Cambiar deudor',
              onPressed: onClear,
              icon: Icon(
                Icons.close_rounded,
                color: AppDesignColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
