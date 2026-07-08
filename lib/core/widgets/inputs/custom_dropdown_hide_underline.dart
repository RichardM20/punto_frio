import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart' show AppDesignTextStyles;
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// Altura máxima por defecto del menú anclado (lista con scroll).
const double kCustomDropdownDefaultMenuMaxHeight = 280;

/// [DropdownButtonHideUnderline] con altura fija compacta para campos con borde.
class CustomDropdownHideUnderline<T> extends StatelessWidget {
  const CustomDropdownHideUnderline({
    super.key,
    this.height = 48,
    this.label,
    this.items,
    this.onChanged,
    this.initialValue,
    this.showDecorationLabel = true,
    this.hintText,
    this.prefixIcon,
    this.borderRadius = 8,
    this.labelText,
    this.menuMaxHeight,
    this.itemHeight = kCustomDropdownDefaultMenuMaxHeight,
    this.opensMenuBelow = true,
  });

  /// Altura del área colapsada (≤ 50 px por defecto).
  final double height;
  final String? label;
  final List<DropdownMenuItem<T>>? items;
  final void Function(T?)? onChanged;
  final T? initialValue;

  /// Si es `false`, no se muestra [label] en el borde; usar [hintText] en el desplegable.
  final bool showDecorationLabel;

  /// Texto cuando no hay valor (solo si [showDecorationLabel] es `false`).
  final String? hintText;

  final Widget? prefixIcon;
  final double borderRadius;
  final String? labelText;

  /// Tope del menú; en [opensMenuBelow] usa scroll si hay más ítems.
  final double? menuMaxHeight;

  /// Altura fija de cada ítem del menú nativo ([DropdownButton]).
  final double? itemHeight;

  /// Si es `true`, el menú se ancla debajo del campo (no abre hacia arriba).
  final bool opensMenuBelow;

  @override
  Widget build(BuildContext context) {
    final decoration = _dropdownInputDecoration(
      borderRadius: borderRadius,
      showDecorationLabel: showDecorationLabel,
      label: label,
      prefixIcon: prefixIcon,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text(
            labelText!,
            style: AppDesignTextStyles.semiboldInter12(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
        ],
        if (opensMenuBelow)
          _CustomDropdownAnchorField<T>(
            height: height,
            decoration: decoration,
            items: items,
            value: initialValue,
            hintText: hintText,
            menuMaxHeight: menuMaxHeight ?? kCustomDropdownDefaultMenuMaxHeight,
            borderRadius: borderRadius,
            onChanged: onChanged,
          )
        else
          InputDecorator(
            decoration: decoration,
            child: Container(
              alignment: Alignment.centerLeft,
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Theme(
                data: _dropdownMenuTheme(context),
                child: DropdownButton<T>(
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  isExpanded: true,
                  itemHeight: itemHeight,
                  menuMaxHeight: menuMaxHeight,
                  borderRadius: BorderRadius.circular(borderRadius),
                  dropdownColor: AppDesignColors.surface,
                  icon: Icon(Icons.expand_more, color: AppDesignColors.outline),
                  style: AppDesignTextStyles.regularInter14(
                    AppDesignColors.onSurface,
                  ),
                  value: initialValue,
                  items: items,
                  onChanged: onChanged,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

InputDecoration _dropdownInputDecoration({
  required double borderRadius,
  required bool showDecorationLabel,
  required String? label,
  required Widget? prefixIcon,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(borderRadius),
  );
  return InputDecoration(
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    labelText: showDecorationLabel ? label : null,
    labelStyle: AppDesignTextStyles.regularInter12(
      AppDesignColors.onSurfaceVariant,
    ),
    hintText: null,
    prefixIcon: prefixIcon,
    prefixIconConstraints: prefixIcon == null
        ? null
        : const BoxConstraints(minWidth: 40, maxWidth: 44, minHeight: 40),
    border: border,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: const BorderSide(color: AppDesignColors.outlineVariant),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: const BorderSide(color: AppDesignColors.primary, width: 2),
    ),
    filled: true,
    fillColor: AppDesignColors.surface,
  );
}

ThemeData _dropdownMenuTheme(BuildContext context) {
  return Theme.of(context).copyWith(
    hoverColor: AppDesignColors.primaryExtraLight,
    focusColor: AppDesignColors.primaryExtraLight,
    splashColor: AppDesignColors.primaryLight.withValues(alpha: 0.35),
    textTheme: Theme.of(context).textTheme.copyWith(
      titleMedium: AppDesignTextStyles.regularInter14(
        AppDesignColors.onSurface,
      ),
      bodyMedium: AppDesignTextStyles.regularInter14(AppDesignColors.onSurface),
    ),
  );
}

/// Campo que abre [showMenu] anclado bajo el botón, con altura máxima fija.
class _CustomDropdownAnchorField<T> extends StatefulWidget {
  const _CustomDropdownAnchorField({
    required this.height,
    required this.decoration,
    required this.items,
    required this.value,
    required this.hintText,
    required this.menuMaxHeight,
    required this.borderRadius,
    required this.onChanged,
  });

  final double height;
  final InputDecoration decoration;
  final List<DropdownMenuItem<T>>? items;
  final T? value;
  final String? hintText;
  final double menuMaxHeight;
  final double borderRadius;
  final void Function(T?)? onChanged;

  @override
  State<_CustomDropdownAnchorField<T>> createState() =>
      _CustomDropdownAnchorFieldState<T>();
}

class _CustomDropdownAnchorFieldState<T>
    extends State<_CustomDropdownAnchorField<T>> {
  final GlobalKey _anchorKey = GlobalKey();

  String _labelFor(T? value) {
    if (value == null) return widget.hintText ?? '';
    for (final item in widget.items ?? <DropdownMenuItem<T>>[]) {
      if (item.value == value) {
        final child = item.child;
        if (child is Text) {
          return child.data ?? child.textSpan?.toPlainText() ?? '';
        }
        return child.toString();
      }
    }
    return widget.hintText ?? '';
  }

  Future<void> _openMenu() async {
    if (widget.onChanged == null) return;
    final items = widget.items;
    if (items == null || items.isEmpty) return;

    final context = _anchorKey.currentContext;
    if (context == null) return;

    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final button = context.findRenderObject()! as RenderBox;
    final offset = button.localToGlobal(Offset.zero, ancestor: overlay);

    final selected = await showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final menuWidth = button.size.width;
        final menuLeft = offset.dx;
        final menuTop = offset.dy + button.size.height;
        final estimatedMenuHeight = items.length * kMinInteractiveDimension;
        final menuHeight = estimatedMenuHeight.clamp(
          0,
          widget.menuMaxHeight,
        );
        final spaceBelow = overlay.size.height - menuTop;
        final showAbove =
            menuHeight > spaceBelow && offset.dy > spaceBelow;
        final top = showAbove
            ? (offset.dy - menuHeight).clamp(0.0, offset.dy)
            : menuTop;

        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => Navigator.of(dialogContext).pop(),
              ),
            ),
            Positioned(
              left: menuLeft,
              top: top,
              width: menuWidth,
              child: Material(
                elevation: 8,
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(widget.borderRadius),
                color: AppDesignColors.surface,
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: widget.menuMaxHeight),
                  child: Scrollbar(
                    thumbVisibility: true,
                    radius: const Radius.circular(4),
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: items.length,
                      itemExtent: kMinInteractiveDimension,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final isSelected = item.value == widget.value;
                        return InkWell(
                          onTap: () =>
                              Navigator.of(dialogContext).pop(item.value),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: DefaultTextStyle(
                                style: AppDesignTextStyles.regularInter14(
                                  isSelected
                                      ? AppDesignColors.primary
                                      : AppDesignColors.onSurface,
                                ),
                                child: item.child,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (selected != null) {
      widget.onChanged?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _labelFor(widget.value);
    final enabled = widget.onChanged != null;

    return InputDecorator(
      key: _anchorKey,
      decoration: widget.decoration,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? _openMenu : null,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Container(
            alignment: Alignment.centerLeft,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppDesignTextStyles.regularInter14(
                      label.isEmpty
                          ? AppDesignColors.onSurfaceVariant
                          : AppDesignColors.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.expand_more, color: AppDesignColors.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
