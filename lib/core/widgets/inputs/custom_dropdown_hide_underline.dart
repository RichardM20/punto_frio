import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart' show AppDesignTextStyles;
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';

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
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );
    final menuTheme = Theme.of(context).copyWith(
      hoverColor: AppDesignColors.primaryExtraLight,
      focusColor: AppDesignColors.primaryExtraLight,
      splashColor: AppDesignColors.primaryLight.withValues(alpha: 0.35),
      textTheme: Theme.of(context).textTheme.copyWith(
        titleMedium: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurface,
        ),
        bodyMedium: AppDesignTextStyles.regularInter14(
          AppDesignColors.onSurface,
        ),
      ),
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
        Flexible(
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              labelText: showDecorationLabel ? label : null,
              labelStyle: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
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
                borderSide: const BorderSide(
                  color: AppDesignColors.outlineVariant,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: const BorderSide(
                  color: AppDesignColors.primary,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: AppDesignColors.surface,
            ),
            child: Container(
              alignment: Alignment.centerLeft,
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Theme(
                data: menuTheme,
                child: DropdownButton<T>(
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  isExpanded: true,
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
        ),
      ],
    );
  }
}
