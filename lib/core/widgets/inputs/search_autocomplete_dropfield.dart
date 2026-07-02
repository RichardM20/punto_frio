import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Altura estándar del campo y del botón compañero en filas de búsqueda.
const double kSearchAutocompleteDropfieldHeight = 50;

/// Botón cuadrado al lado de [SearchAutocompleteDropfield] (escáner, nuevo deudor, etc.).
class SearchDropfieldCompanionButton extends StatelessWidget {
  const SearchDropfieldCompanionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = kSearchAutocompleteDropfieldHeight,
    this.iconSize = 24,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppDesignColors.primary,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: AppDesignColors.onPrimary,
            size: iconSize,
          ),
        ),
      ),
    );

    if (tooltip == null || tooltip!.isEmpty) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Campo de búsqueda con panel desplegable flotante reutilizable.
///
/// Usado en ventas (productos) y fiados (deudores). El contenido de cada fila
/// lo define [optionBuilder]; la lógica de filtrado, [optionsBuilder].
class SearchAutocompleteDropfield<T extends Object> extends StatefulWidget {
  const SearchAutocompleteDropfield({
    super.key,
    required this.textEditingController,
    required this.optionsBuilder,
    required this.onSelected,
    required this.optionBuilder,
    this.onQueryChanged,
    this.onSearchReset,
    this.hintText = 'Buscar',
    this.prefixIcon = Icons.search_rounded,
    this.optionsMaxHeight = 240,
    this.fieldHeight = kSearchAutocompleteDropfieldHeight,
    this.borderRadius = 12,
    this.displayStringForOption,
  });

  final TextEditingController textEditingController;
  final Iterable<T> Function(TextEditingValue value) optionsBuilder;
  final ValueChanged<T> onSelected;
  final Widget Function(BuildContext context, T option, VoidCallback onSelect)
  optionBuilder;
  final ValueChanged<String>? onQueryChanged;
  final VoidCallback? onSearchReset;
  final String hintText;
  final IconData prefixIcon;
  final double optionsMaxHeight;
  final double fieldHeight;
  final double borderRadius;
  final String Function(T option)? displayStringForOption;

  @override
  State<SearchAutocompleteDropfield<T>> createState() =>
      _SearchAutocompleteDropfieldState<T>();
}

class _SearchAutocompleteDropfieldState<T extends Object>
    extends State<SearchAutocompleteDropfield<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.textEditingController.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(SearchAutocompleteDropfield<T> oldWidget) {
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

  void _selectOption(T option) {
    _focusNode.unfocus();
    widget.onSelected(option);
  }

  InputDecoration _fieldDecoration({required bool hasText}) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      borderSide: const BorderSide(color: AppDesignColors.outlineVariant),
    );

    return InputDecoration(
      isDense: true,
      hintText: widget.hintText,
      hintStyle: AppDesignTextStyles.regularInter12(
        AppDesignColors.onSurfaceVariant,
      ),
      prefixIcon: Icon(
        widget.prefixIcon,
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
        borderRadius: BorderRadius.circular(widget.borderRadius),
        borderSide: const BorderSide(color: AppDesignColors.primary, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<T>(
      textEditingController: widget.textEditingController,
      focusNode: _focusNode,
      displayStringForOption:
          widget.displayStringForOption ?? (_) => '',
      optionsBuilder: widget.optionsBuilder,
      onSelected: _selectOption,
      fieldViewBuilder:
          (context, fieldController, fieldFocus, onFieldSubmitted) {
            return SizedBox(
              height: widget.fieldHeight,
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
            borderRadius: BorderRadius.circular(widget.borderRadius),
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
                  return widget.optionBuilder(
                    context,
                    option,
                    () => onSelected(option),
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
