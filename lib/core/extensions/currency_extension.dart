import 'package:intl/intl.dart';

extension CurrencyExtension on num {
  /// Convierte un número a formato de moneda colombiana: $ 20.000
  String get toCOP {
    // Formato manual: $ 20.000
    final formatter = NumberFormat('#,###', 'es_CO');
    return '\$${formatter.format(this).replaceAll(',', '.')}';
  }
}
