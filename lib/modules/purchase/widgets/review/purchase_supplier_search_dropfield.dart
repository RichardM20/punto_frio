import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/supplier/supplier_model.dart';

/// Campo de búsqueda con panel desplegable para elegir proveedor en compra.
class PurchaseSupplierSearchDropfield extends StatelessWidget {
  const PurchaseSupplierSearchDropfield({
    super.key,
    required this.textEditingController,
    required this.suppliers,
    required this.onSupplierSelected,
    this.onQueryChanged,
    this.onSearchReset,
    this.hintText = 'Buscar proveedor',
    this.optionsMaxHeight = 240,
    this.maxResults = kDefaultMaxSupplierAutocompleteFiltered,
  });

  final TextEditingController textEditingController;
  final List<SupplierModel> suppliers;
  final ValueChanged<SupplierModel> onSupplierSelected;
  final ValueChanged<String>? onQueryChanged;
  final VoidCallback? onSearchReset;
  final String hintText;
  final double optionsMaxHeight;
  final int maxResults;

  @override
  Widget build(BuildContext context) {
    return SearchAutocompleteDropfield<SupplierModel>(
      textEditingController: textEditingController,
      hintText: hintText,
      prefixIcon: Icons.local_shipping_outlined,
      optionsMaxHeight: optionsMaxHeight,
      onQueryChanged: onQueryChanged,
      onSearchReset: onSearchReset,
      onSelected: onSupplierSelected,
      optionsBuilder: (value) => suppliersForAutocompleteOptions(
        suppliers: suppliers,
        query: value.text,
        maxWhenFiltered: maxResults,
      ),
      optionBuilder: (context, supplier, onSelect) {
        return _PurchaseSupplierDropfieldOptionRow(
          supplier: supplier,
          onSelect: onSelect,
        );
      },
    );
  }
}

class _PurchaseSupplierDropfieldOptionRow extends StatelessWidget {
  const _PurchaseSupplierDropfieldOptionRow({
    required this.supplier,
    required this.onSelect,
  });

  final SupplierModel supplier;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final initial = supplier.name.trim().isNotEmpty
        ? supplier.name.trim().characters.first.toUpperCase()
        : '?';

    return SearchDropfieldOptionRow(
      title: supplier.name,
      subtitle: supplier.phone.trim().isEmpty ? null : supplier.phone.trim(),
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
