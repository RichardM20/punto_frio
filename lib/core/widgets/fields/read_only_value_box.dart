import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

/// Caja con borde para mostrar un valor de solo lectura (sin input).
///
/// Altura fija 48 px; admite [suffix] opcional a la derecha (p. ej. «Unds»).
class ReadOnlyValueBox extends StatelessWidget {
  const ReadOnlyValueBox({
    super.key,
    required this.value,
    this.suffix,
    required this.backgroundColor,
    required this.borderColor,
    this.valueColor,
    this.textAlign = TextAlign.center,
  });

  /// Texto principal (precio formateado, nombre, factor, etc.).
  final String value;

  /// Sufijo compacto alineado a la derecha; `null` si no aplica.
  final String? suffix;

  final Color backgroundColor;
  final Color borderColor;

  /// Color del valor; por defecto [AppDesignTokens.onSurface].
  final Color? valueColor;

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: Text(
              value,
              textAlign: textAlign,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: valueColor ?? AppDesignTokens.onSurface,
              ),
            ),
          ),
          if (suffix != null)
            Text(
              suffix!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
        ],
      ),
    );
  }
}
