import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sale_product_lookup_options.dart';

/// Campo de búsqueda con panel desplegable flotante para la pantalla de ventas.
class SalesProductSearchDropfield extends StatelessWidget {
  const SalesProductSearchDropfield({
    super.key,
    required this.textEditingController,
    required this.products,
    required this.onOptionSelected,
    this.onQueryChanged,
    this.onSearchReset,
    this.hintText = 'Buscar producto',
    this.optionsMaxHeight = 240,
    this.maxResults = 8,
  });

  final TextEditingController textEditingController;
  final List<ProductModel> products;
  final ValueChanged<SaleProductLookupOption> onOptionSelected;
  final ValueChanged<String>? onQueryChanged;
  final VoidCallback? onSearchReset;
  final String hintText;
  final double optionsMaxHeight;
  final int maxResults;

  @override
  Widget build(BuildContext context) {
    return SearchAutocompleteDropfield<SaleProductLookupOption>(
      textEditingController: textEditingController,
      hintText: hintText,
      optionsMaxHeight: optionsMaxHeight,
      onQueryChanged: onQueryChanged,
      onSearchReset: onSearchReset,
      onSelected: onOptionSelected,
      optionsBuilder: (value) {
        final query = value.text.trim();
        if (query.isEmpty) {
          return const Iterable<SaleProductLookupOption>.empty();
        }
        return saleProductLookupOptions(
          products: products,
          query: query,
          maxWhenFiltered: maxResults,
        );
      },
      optionBuilder: (context, option, onSelect) {
        return _SalesProductDropfieldOptionRow(
          option: option,
          onAdd: onSelect,
        );
      },
    );
  }
}

class _SalesProductDropfieldOptionRow extends StatelessWidget {
  const _SalesProductDropfieldOptionRow({
    required this.option,
    required this.onAdd,
  });

  final SaleProductLookupOption option;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final hasPresentation =
        option.presentationId != null &&
        option.presentationName != null &&
        option.presentationName!.trim().isNotEmpty;

    return SearchDropfieldOptionRow(
      title: hasPresentation ? option.product.name : option.displayLabel,
      subtitle: hasPresentation ? option.presentationName!.trim() : null,
      actionIcon: Icons.add,
      actionTooltip: 'Agregar',
      onSelect: onAdd,
    );
  }
}
