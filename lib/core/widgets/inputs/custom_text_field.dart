import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final IconData? icon;
  final bool isNumber;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? hintText;
  final int? maxLength;
  final int? maxLines;

  /// Texto fijo al final del campo (ej. `%` en porcentajes).
  final String? suffixText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final void Function(String)? onChanged;
  final String? labelText;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;
  const CustomTextField({
    super.key,
    this.controller,
    this.icon,
    this.isNumber = false,
    this.obscureText = false,
    this.validator,
    this.suffixIcon,
    this.hintText,
    this.maxLength,
    this.maxLines = 1,
    this.suffixText,
    this.keyboardType,
    this.onChanged,
    this.labelText,
    this.focusNode,
    this.onEditingComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text(labelText!, style: AppDesignTextStyles.semiboldInter12()),
          const SizedBox(height: 4),
        ],

        Flexible(
          child: TextFormField(
            obscureText: obscureText,
            controller: controller,
            focusNode: focusNode,
            maxLength: maxLength,
            maxLines: maxLines,
            keyboardType: isNumber
                ? TextInputType.number
                : keyboardType ?? TextInputType.text,
            // Restringe la entrada a solo números si es necesario
            inputFormatters: isNumber
                ? [FilteringTextInputFormatter.digitsOnly]
                : null,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            onTapOutside: (event) => FocusScope.of(context).unfocus(),

            decoration: InputDecoration(
              suffixIcon: suffixIcon,
              suffixText: suffixText,
              hintText: hintText,
              hintStyle: AppDesignTextStyles.regularInter14(
                AppDesignColors.hint,
              ),
              prefixIcon: icon != null ? Icon(icon) : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppDesignColors.outlineVariant,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppDesignColors.outlineVariant,
                ),
              ),
              filled: true,
              fillColor: AppDesignColors.surface,
            ),
            // Validación por defecto si no se pasa una personalizada
            validator:
                validator ??
                (val) => val == null || val.isEmpty ? 'Requerido' : null,
          ),
        ),
      ],
    );
  }
}

/// Campo multilinea de uso transversal para notas y observaciones opcionales.
class CustomMultilineTextField extends StatelessWidget {
  const CustomMultilineTextField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.minLines = 2,
    this.maxLines = 4,
    this.maxLength,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text(labelText!, style: AppDesignTextStyles.semiboldInter12()),
          const SizedBox(height: 4),
        ],
        TextFormField(
          controller: controller,
          onTapOutside: (event) => FocusScope.of(context).unfocus(),
          onChanged: onChanged,
          keyboardType: TextInputType.multiline,
          minLines: minLines,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppDesignColors.outlineVariant,
              ),
            ),
            hintText: hintText,
            hintStyle: AppDesignTextStyles.regularInter14(AppDesignColors.hint),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: AppDesignColors.surface,
          ),
        ),
      ],
    );
  }
}

/// Campo para montos en COP: misma altura y alineación que [CustomTextField]
/// (relleno [AppDesignColors.surface], radio 8); separadores vía [DecimalTextInputFormatter].
/// Parsear con [extractNumbersOnly].
class PriceInputField extends StatelessWidget {
  const PriceInputField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.showCurrencyPrefix = true,
    this.validator,
    this.onChanged,
    this.focusNode,
    this.onEditingComplete,
  });
  final String? labelText;
  final TextEditingController controller;
  final String? hintText;
  final IconData? prefixIcon;

  /// `false` cuando el label ya indica COP y no quieres `$` adicional.
  final bool showCurrencyPrefix;

  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final FocusNode? focusNode;
  final VoidCallback? onEditingComplete;

  static final List<TextInputFormatter> _copFormatters = [
    FilteringTextInputFormatter.digitsOnly,
    DecimalTextInputFormatter(),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text(labelText!, style: AppDesignTextStyles.semiboldInter12()),
          const SizedBox(height: 4),
        ],
        Flexible(
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            textAlign: TextAlign.start,
            keyboardType: TextInputType.number,
            inputFormatters: _copFormatters,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            onTapOutside: (event) => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppDesignColors.outlineVariant,
                ),
              ),
              hintText: hintText,
              hintStyle: AppDesignTextStyles.regularInter14(
                AppDesignColors.hint,
              ),
              prefixText: showCurrencyPrefix ? '\$ ' : null,
              prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppDesignColors.outlineVariant,
                ),
              ),
              filled: true,
              fillColor: AppDesignColors.surface,
            ),
            validator:
                validator ??
                (val) => val == null || val.trim().isEmpty ? '!' : null,
          ),
        ),
      ],
    );
  }
}

/// Campo numérico compacto para cantidades en filas (stock, contadores en tarjetas).
///
/// Sin etiqueta superior ni [Flexible]; ancho fijo y texto alineado a la derecha.
/// A diferencia de [CustomTextField], no aplica validación «Requerido» por defecto.
class CompactNumericField extends StatelessWidget {
  const CompactNumericField({
    super.key,
    required this.controller,
    this.width = 80,
    this.expandWidth = false,
    this.height = 44,
    this.onChanged,
    this.onEditingComplete,
    this.textAlign = TextAlign.right,
    this.suffixText,
    this.borderless = false,
  });

  final TextEditingController controller;
  final double? width;
  final double height;
  final void Function(String)? onChanged;
  final VoidCallback? onEditingComplete;
  final TextAlign textAlign;

  final String? suffixText;

  /// Ocupa todo el ancho del contenedor padre (p. ej. columna de tabla).
  final bool expandWidth;

  /// Sin borde propio (p. ej. cantidad dentro del stepper del carrito).
  final bool borderless;

  @override
  Widget build(BuildContext context) {
    final noBorder = InputBorder.none;
    final outlined = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppDesignColors.divider),
    );

    return SizedBox(
      width: expandWidth ? double.infinity : width,
      height: height,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.done,
        onEditingComplete: () {
          onEditingComplete?.call();
          FocusScope.of(context).unfocus();
        },
        onTapOutside: (event) => FocusScope.of(context).unfocus(),
        textAlign: textAlign,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppDesignTextStyles.extraBoldInter16(
          AppDesignColors.primary,
        ).copyWith(height: 1.2),
        decoration: InputDecoration(
          filled: !borderless,
          fillColor: AppDesignColors.surface,
          isDense: true,
          suffixText: suffixText,
          suffixStyle: AppDesignTextStyles.semiboldInter12(
            AppDesignColors.onSurfaceVariant,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: borderless ? 2 : 10,
            vertical: borderless ? 8 : 10,
          ),
          border: borderless ? noBorder : outlined,
          enabledBorder: borderless ? noBorder : outlined,
          focusedBorder: borderless
              ? noBorder
              : const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(
                    color: AppDesignColors.primary,
                    width: 1.5,
                  ),
                ),
        ),
      ),
    );
  }
}

class SearchProductInput extends StatefulWidget {
  const SearchProductInput({
    super.key,
    required this.onChanged,
    required this.controller,
    this.hintText = 'Escribe para filtrar',
    this.padding,
  });

  final void Function(String)? onChanged;
  final TextEditingController controller;
  final String? hintText;
  final EdgeInsetsGeometry? padding;

  @override
  State<SearchProductInput> createState() => _SearchProductInputState();
}

class _SearchProductInputState extends State<SearchProductInput> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding ?? const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: CustomTextField(
        controller: widget.controller,
        hintText: widget.hintText,
        icon: Icons.search,
        suffixIcon: widget.controller.text.isNotEmpty
            ? IconButton(
                tooltip: 'Limpiar',
                icon: Icon(Icons.clear_rounded),
                onPressed: () {
                  widget.onChanged?.call('');
                  widget.controller.clear();
                  setState(() {});
                },
              )
            : null,
        validator: (_) => null,
        onChanged: (value) {
          widget.onChanged?.call(value);
          setState(() {});
        },
      ),
    );
  }
}
