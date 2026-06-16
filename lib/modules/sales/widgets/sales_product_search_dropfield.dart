import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/models/inventory/product_model.dart';
import 'package:punto_frio_donde_angel/modules/sales/utils/sale_product_lookup_options.dart';

/// Campo de búsqueda con panel desplegable flotante para la pantalla de ventas.
class SalesProductSearchDropfield extends StatefulWidget {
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
  State<SalesProductSearchDropfield> createState() =>
      _SalesProductSearchDropfieldState();
}

class _SalesProductSearchDropfieldState
    extends State<SalesProductSearchDropfield> {
  final FocusNode _focusNode = FocusNode();

  static const _fieldHeight = 50.0;
  static const _borderRadius = 12.0;

  @override
  void initState() {
    super.initState();
    widget.textEditingController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(SalesProductSearchDropfield oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.textEditingController != widget.textEditingController) {
      oldWidget.textEditingController.removeListener(_onTextChanged);
      widget.textEditingController.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.textEditingController.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  void _clearField() {
    if (widget.onSearchReset != null) {
      widget.onSearchReset!();
      return;
    }
    widget.textEditingController.clear();
    widget.onQueryChanged?.call('');
    setState(() {});
  }

  void _selectOption(SaleProductLookupOption option) {
    _focusNode.unfocus();
    widget.onOptionSelected(option);
  }

  InputDecoration _fieldDecoration({required bool hasText}) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(_borderRadius),
      borderSide: const BorderSide(color: AppDesignColors.outlineVariant),
    );

    return InputDecoration(
      isDense: true,
      hintText: widget.hintText,
      hintStyle: AppDesignTextStyles.regularInter12(
        AppDesignColors.onSurfaceVariant,
      ),
      prefixIcon: Icon(
        Icons.search_rounded,
        size: 20,
        color: AppDesignColors.outline,
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 40,
        maxWidth: 44,
        minHeight: 40,
      ),
      suffixIcon: hasText
          ? IconButton(
              tooltip: 'Limpiar',
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: AppDesignColors.onSurfaceVariant,
              ),
              onPressed: _clearField,
            )
          : null,
      filled: true,
      fillColor: AppDesignColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      border: outline,
      enabledBorder: outline,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
        borderSide: const BorderSide(color: AppDesignColors.primary, width: 2),
      ),
    );
  }

  Iterable<SaleProductLookupOption> _optionsBuilder(TextEditingValue value) {
    final query = value.text.trim();
    if (query.isEmpty) return const Iterable<SaleProductLookupOption>.empty();

    return saleProductLookupOptions(
      products: widget.products,
      query: query,
      maxWhenFiltered: widget.maxResults,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<SaleProductLookupOption>(
      textEditingController: widget.textEditingController,
      focusNode: _focusNode,
      // No volcar el nombre al campo: el buscador se reinicia al elegir producto.
      displayStringForOption: (_) => '',
      optionsBuilder: _optionsBuilder,
      onSelected: _selectOption,
      fieldViewBuilder:
          (context, fieldController, fieldFocus, onFieldSubmitted) {
            return SizedBox(
              height: _fieldHeight,
              child: TextField(
                controller: fieldController,
                focusNode: fieldFocus,
                textInputAction: TextInputAction.search,
                style: AppDesignTextStyles.semiboldInter16(
                  AppDesignColors.onSurface,
                ),
                decoration: _fieldDecoration(
                  hasText: fieldController.text.isNotEmpty,
                ),
                onChanged: (value) {
                  widget.onQueryChanged?.call(value);
                  setState(() {});
                },
                onSubmitted: (_) => onFieldSubmitted(),
              ),
            );
          },
      optionsViewBuilder: (context, onSelected, options) {
        final items = options.toList();
        if (items.isEmpty) return const SizedBox.shrink();

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 8,
            shadowColor: AppDesignColors.primaryDark.withValues(alpha: 0.12),
            color: AppDesignColors.surface,
            borderRadius: BorderRadius.circular(_borderRadius),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: widget.optionsMaxHeight),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: items.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  thickness: 1,
                  color: AppDesignColors.borderSubtle,
                ),
                itemBuilder: (context, index) {
                  final option = items[index];
                  return _SalesProductDropfieldOptionRow(
                    option: option,
                    onAdd: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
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

    return InkWell(
      onTap: onAdd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasPresentation ? option.product.name : option.displayLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTextStyles.boldInter14(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  if (hasPresentation) ...[
                    const SizedBox(height: 2),
                    Text(
                      option.presentationName!.trim(),
                      style: AppDesignTextStyles.regularInter12(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: AppDesignColors.primary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onAdd,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.add,
                    size: 20,
                    color: AppDesignColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
