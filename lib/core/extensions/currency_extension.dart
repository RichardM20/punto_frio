import 'package:intl/intl.dart';

extension CurrencyExtension on num {
  /// Convierte un número a formato de moneda colombiana: $ 20.000
  String get toCOP {
    // Formato manual: $ 20.000
    final formatter = NumberFormat('#,###', 'es_CO');
    return '\$${formatter.format(this).replaceAll(',', '.')}';
  }

  /// Montos de costo con hasta 2 decimales: $ 1.541,67 o $ 37.000,00
  String get toCOPCost {
    final formatter = NumberFormat('#,##0.00', 'es_CO');
    return '\$${formatter.format(this).replaceAll(',', '.')}';
  }
}
