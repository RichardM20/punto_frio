import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/debt/debtor_model.dart';

/// Campo de búsqueda con panel desplegable para elegir deudor al crear un fiado.
class CreateDebtDebtorSearchDropfield extends StatelessWidget {
  const CreateDebtDebtorSearchDropfield({
    super.key,
    required this.textEditingController,
    required this.debtors,
    required this.onDebtorSelected,
    this.onQueryChanged,
    this.onSearchReset,
    this.hintText = 'Buscar deudor',
    this.optionsMaxHeight = 240,
    this.maxResults = kDefaultMaxDebtorAutocompleteFiltered,
  });

  final TextEditingController textEditingController;
  final List<DebtorModel> debtors;
  final ValueChanged<DebtorModel> onDebtorSelected;
  final ValueChanged<String>? onQueryChanged;
  final VoidCallback? onSearchReset;
  final String hintText;
  final double optionsMaxHeight;
  final int maxResults;

  @override
  Widget build(BuildContext context) {
    return SearchAutocompleteDropfield<DebtorModel>(
      textEditingController: textEditingController,
      hintText: hintText,
      prefixIcon: Icons.person_search_outlined,
      optionsMaxHeight: optionsMaxHeight,
      onQueryChanged: onQueryChanged,
      onSearchReset: onSearchReset,
      onSelected: onDebtorSelected,
      optionsBuilder: (value) => debtorsForAutocompleteOptions(
        debtors: debtors,
        query: value.text,
        maxWhenFiltered: maxResults,
      ),
      optionBuilder: (context, debtor, onSelect) {
        return _CreateDebtDebtorDropfieldOptionRow(
          debtor: debtor,
          onSelect: onSelect,
        );
      },
    );
  }
}

class _CreateDebtDebtorDropfieldOptionRow extends StatelessWidget {
  const _CreateDebtDebtorDropfieldOptionRow({
    required this.debtor,
    required this.onSelect,
  });

  final DebtorModel debtor;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final initial = debtor.name.trim().isNotEmpty
        ? debtor.name.trim().characters.first.toUpperCase()
        : '?';

    return SearchDropfieldOptionRow(
      title: debtor.name,
      subtitle: debtor.phone.trim().isEmpty ? null : debtor.phone.trim(),
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: AppDesignColors.primaryExtraLight,
        foregroundColor: AppDesignColors.primary,
        child: Text(
          initial,
          style: AppDesignTextStyles.boldInter14(),
        ),
      ),
      actionIcon: Icons.check_rounded,
      actionTooltip: 'Seleccionar',
      onSelect: onSelect,
    );
  }
}
