import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

/// [DropdownButtonHideUnderline] con altura fija compacta para campos con borde.
class CustomDropdownHideUnderline<T> extends StatelessWidget {
  const CustomDropdownHideUnderline({
    super.key,
    this.height = 50,
    this.label,
    this.items,
    this.onChanged,
    this.initialValue,
    this.showDecorationLabel = true,
    this.hintText,
    this.prefixIcon,
    this.borderRadius = 8,
    this.labelText,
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
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text(
            labelText!,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
        ],
        Flexible(
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              labelText: showDecorationLabel ? label : null,
              hintText: null,
              prefixIcon: prefixIcon,
              prefixIconConstraints: prefixIcon == null
                  ? null
                  : const BoxConstraints(
                      minWidth: 40,
                      maxWidth: 44,
                      minHeight: 40,
                    ),
              border: border,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(color: Colors.grey.shade400),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(color: AppDesignColors.primary, width: 2),
              ),
            ),
            child: Container(
              alignment: Alignment.centerLeft,
              height: height,
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: DropdownButton<T>(
                underline: const SizedBox.shrink(),
                isDense: true,
                isExpanded: true,
                icon: Icon(Icons.expand_more, color: AppDesignColors.outline),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppDesignColors.onSurface,
                  fontSize: 15,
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
