import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool isNumber;
  final bool obscureText;
  final Widget? suffixIcon;
  /// Texto fijo al final del campo (ej. `%` en porcentajes).
  final String? suffixText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final void Function(String)? onChanged;
  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
     this.icon,
    this.isNumber = false,
    this.obscureText = false,
    this.validator,
    this.suffixIcon,
    this.suffixText,
    this.keyboardType,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: obscureText,
      controller: controller,
      keyboardType: isNumber
          ? TextInputType.number
          : keyboardType ?? TextInputType.text,
      // Restringe la entrada a solo números si es necesario
      inputFormatters: isNumber
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      onChanged: onChanged,
      decoration: InputDecoration(
        suffixIcon: suffixIcon,
        suffixText: suffixText,
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      // Validación por defecto si no se pasa una personalizada
      validator:
          validator ?? (val) => val == null || val.isEmpty ? 'Requerido' : null,
    );
  }
}

class PriceInputField extends StatelessWidget {
  final TextEditingController controller;

  const PriceInputField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: TextFormField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          prefixText: '\$',
          contentPadding: const EdgeInsets.symmetric(horizontal: 5),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.amber, width: 2),
          ),
        ),
        validator: (val) => val == null || val.isEmpty ? '!' : null,
      ),
    );
  }
}
