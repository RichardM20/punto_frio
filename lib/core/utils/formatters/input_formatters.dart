import 'package:flutter/services.dart';

class DecimalTextInputFormatter extends TextInputFormatter {
  final int decimalRange;

  DecimalTextInputFormatter({this.decimalRange = 2}) : assert(decimalRange > 0);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text == '') {
      return newValue;
    }

    // Valida que no se coloquen caracteres distintos a ","
    if (RegExp(r'[^\d,]').hasMatch(text)) {
      return oldValue;
    }

    // Valida que solo se ingresen números
    if (!isValidOnlyNumber(text.replaceAll(',', '').replaceAll('.', ''))) {
      return oldValue;
    }

    if (text == '.') {
      return TextEditingValue(
        text: '0.',
        selection: TextSelection.fromPosition(const TextPosition(offset: 2)),
      );
    }

    final parts = text.split('.');

    if (parts.length > 2) {
      return oldValue;
    }

    // Validar segunda parte (después del punto): máximo 2 dígitos para centavos
    if (parts.length == 2 && parts[1].length > 2) {
      return oldValue;
    }

    // Formatear primera parte con separador de miles
    String formattedText = _formatColombianCurrency(parts[0]);

    // Agregar decimales si existen
    if (parts.length == 2) {
      formattedText += '.${parts[1]}';
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.fromPosition(
        TextPosition(offset: formattedText.length),
      ),
    );
  }

  String _formatColombianCurrency(String value) {
    // Remover comas existentes
    value = value.replaceAll(',', '');

    if (value.isEmpty) return '';

    // Agregar comas cada 3 dígitos desde la derecha
    final buffer = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      final count = value.length - i;
      if (count != value.length && count % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(value[i]);
    }

    return buffer.toString();
  }
}

//Valida que el input solo tenga numeros
class OnlyNumberInputFormatter extends TextInputFormatter {
  OnlyNumberInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text == '') {
      return newValue;
    }
    if (!isValidOnlyNumber(text)) {
      return oldValue;
    }

    return newValue;
  }
}

//Valida que el texto solo tenga numeros
bool isValidOnlyNumber(String value) =>
    RegExp(r'^[0-9]+$').hasMatch(value.trim());

/// Extrae solo los dígitos de un texto, removiendo puntos y comas
int? extractNumbersOnly(String value) {
  return int.tryParse(value.replaceAll(RegExp(r'[^\d]'), ''));
}

/// Extrae números incluyendo decimales
double? extractNumbersAsDouble(String value) {
  return double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), ''));
}

/// Extrae números incluyendo decimales
String extractNumbersAsString(String value) {
  return value.replaceAll(RegExp(r'[^\d.]'), '');
}
