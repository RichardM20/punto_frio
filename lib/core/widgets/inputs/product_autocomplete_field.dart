import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/products/product_autocomplete_options.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';

String _defaultProductSubtitle(ProductModel p) =>
    '${p.stockUnits} u. en inventario';

/// [RawAutocomplete] de productos por nombre: campo de búsqueda, lista desplegable y
/// limpieza rápida.
///
/// Pasar **o** [products] (usa [productsForAutocompleteOptions]) **o**
/// [optionsBuilder] personalizado, no ambos.
class ProductAutocompleteField extends StatefulWidget {
  /// Crea el campo enlazado a [textEditingController] y [focusNode] del padre.
  const ProductAutocompleteField({
    super.key,
    required this.textEditingController,
    required this.focusNode,
    required this.onSelected,
    this.products,
    this.optionsBuilder,
    this.labelText = 'Buscar producto',
    this.hintText = 'Ej. águila, poker…',
    this.textInputAction = TextInputAction.next,
    this.optionsMaxHeight = 260,
    this.subtitleForProduct,
    this.maxWhenEmptyQuery = kDefaultMaxAutocompleteEmptyQuery,
    this.maxWhenFiltered = kDefaultMaxAutocompleteFiltered,
  }) : assert(
          (products != null) ^ (optionsBuilder != null),
          'Indica solo products o solo optionsBuilder.',
        );

  final TextEditingController textEditingController;
  final FocusNode focusNode;

  /// Catálogo para el filtro por nombre por defecto (ver [productsForAutocompleteOptions]).
  final Iterable<ProductModel>? products;

  /// Si no usas [products], misma semántica que [RawAutocomplete.optionsBuilder].
  final Iterable<ProductModel> Function(TextEditingValue value)? optionsBuilder;

  final ValueChanged<ProductModel> onSelected;

  /// Límites si usas [products]; ignorados si pasas [optionsBuilder].
  final int maxWhenEmptyQuery;
  final int maxWhenFiltered;

  final String labelText;
  final String hintText;
  final TextInputAction textInputAction;

  /// Altura máxima del panel de sugerencias.
  final double optionsMaxHeight;

  /// Texto bajo el nombre (por defecto stock). Pasar `(_) => ''` para ocultar.
  final String Function(ProductModel product)? subtitleForProduct;

  @override
  State<ProductAutocompleteField> createState() =>
      _ProductAutocompleteFieldState();
}

class _ProductAutocompleteFieldState extends State<ProductAutocompleteField> {
  void _onControllerTick() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    widget.textEditingController.addListener(_onControllerTick);
  }

  @override
  void didUpdateWidget(ProductAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.textEditingController != widget.textEditingController) {
      oldWidget.textEditingController.removeListener(_onControllerTick);
      widget.textEditingController.addListener(_onControllerTick);
    }
  }

  @override
  void dispose() {
    widget.textEditingController.removeListener(_onControllerTick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final subtitle = widget.subtitleForProduct ?? _defaultProductSubtitle;

    Iterable<ProductModel> optionsBuilder(TextEditingValue value) {
      if (widget.optionsBuilder != null) {
        return widget.optionsBuilder!(value);
      }
      return productsForAutocompleteOptions(
        products: widget.products!,
        query: value.text,
        maxWhenEmptyQuery: widget.maxWhenEmptyQuery,
        maxWhenFiltered: widget.maxWhenFiltered,
      );
    }

    return RawAutocomplete<ProductModel>(
      textEditingController: widget.textEditingController,
      focusNode: widget.focusNode,
      displayStringForOption: (p) => p.name,
      optionsBuilder: optionsBuilder,
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController fieldController,
            FocusNode fieldFocus,
            VoidCallback onSubmitted,
          ) {
            return TextField(
              controller: fieldController,
              focusNode: fieldFocus,
              textInputAction: widget.textInputAction,
              decoration: InputDecoration(
                labelText: widget.labelText,
                hintText: widget.hintText,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppDesignColors.primary,
                ),
                suffixIcon: fieldController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpiar',
                        icon: Icon(
                          Icons.clear_rounded,
                          color: AppDesignColors.onSurfaceVariant,
                        ),
                        onPressed: () {
                          fieldController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: AppDesignColors.outlineVariant.withValues(
                  alpha: 0.35,
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => onSubmitted(),
            );
          },
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<ProductModel> onSelected,
            Iterable<ProductModel> options,
          ) {
            final opts = options.toList();
            if (opts.isEmpty) {
              return const SizedBox.shrink();
            }
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                color: cs.surfaceContainerLowest,
                shadowColor: Colors.black26,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: widget.optionsMaxHeight),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: opts.length,
                      separatorBuilder: (_, unusedIndex) => Divider(
                        height: 1,
                        color: AppDesignColors.outlineVariant.withValues(alpha: 0.5),
                      ),
                      itemBuilder: (context, index) {
                        final p = opts[index];
                        final sub = subtitle(p);
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            backgroundColor: cs.primaryContainer.withValues(
                              alpha: 0.6,
                            ),
                            foregroundColor: cs.onPrimaryContainer,
                            child: Text(
                              p.name.isNotEmpty
                                  ? p.name.characters.first.toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          title: Text(
                            p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: sub.isEmpty
                              ? null
                              : Text(
                                  sub,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppDesignColors.onSurfaceVariant,
                                  ),
                                ),
                          onTap: () => onSelected(p),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
      onSelected: widget.onSelected,
    );
  }
}
