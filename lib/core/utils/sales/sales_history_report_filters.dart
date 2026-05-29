import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/general/payment_split.dart';

/// Sin filtro por tipo de cuenta en historial de ventas.
const String kSalesHistoryAccountTypeAll = '';

/// Solo ventas cobradas íntegramente en efectivo.
const String kSalesHistoryAccountTypeCash = 'cash';

/// Solo ventas cobradas íntegramente en cuenta bancaria.
const String kSalesHistoryAccountTypeBank = 'bank';

/// Ventas con pago mixto (efectivo + banco).
const String kSalesHistoryAccountTypeMixed = 'mixed';

/// Sin filtro por operador (dueño o ayudante).
const String kSalesHistoryOperatorAll = '';

/// Perfil de cobro inferido desde los tramos de una venta.
enum SalePaymentProfile {
  cashOnly,
  bankOnly,
  mixed,
  unknown,
}

/// Etiqueta legible para chips de filtro por tipo de cuenta.
String salesHistoryAccountTypeLabel(String filterId) {
  return switch (filterId) {
    kSalesHistoryAccountTypeCash => 'Efectivo',
    kSalesHistoryAccountTypeBank => 'Cuenta bancaria',
    kSalesHistoryAccountTypeMixed => 'Mixto',
    _ => 'Todos',
  };
}

/// Clasifica tramos de pago para el filtro de historial.
SalePaymentProfile classifySalePaymentProfile(List<PaymentSplit> splits) {
  if (splits.isEmpty) return SalePaymentProfile.unknown;
  final types = splits
      .map((s) => AccountType.fromValue(s.paymentMethod))
      .toSet();
  final hasCash = types.contains(AccountType.cash);
  final hasBank = types.contains(AccountType.bank);
  if (hasCash && hasBank) return SalePaymentProfile.mixed;
  if (hasCash) return SalePaymentProfile.cashOnly;
  if (hasBank) return SalePaymentProfile.bankOnly;
  return SalePaymentProfile.unknown;
}

/// `true` si la venta cumple el filtro de tipo de cuenta activo.
bool saleMatchesAccountTypeFilter(
  SalePaymentProfile profile,
  String filterId,
) {
  if (filterId == kSalesHistoryAccountTypeAll) return true;
  return switch (filterId) {
    kSalesHistoryAccountTypeCash => profile == SalePaymentProfile.cashOnly,
    kSalesHistoryAccountTypeBank => profile == SalePaymentProfile.bankOnly,
    kSalesHistoryAccountTypeMixed => profile == SalePaymentProfile.mixed,
    _ => true,
  };
}

/// `true` si la venta coincide con el operador seleccionado ([userName] en venta).
bool saleMatchesOperatorFilter(String saleUserName, String operatorFilter) {
  if (operatorFilter == kSalesHistoryOperatorAll) return true;
  return saleUserName.trim().toLowerCase() ==
      operatorFilter.trim().toLowerCase();
}

/// Opción de operador para chips (nombre visible = id del filtro).
class SalesHistoryOperatorOption {
  const SalesHistoryOperatorOption({
    required this.id,
    required this.label,
  });

  /// Valor del filtro (`kSalesHistoryOperatorAll` o `user_name`).
  final String id;

  final String label;
}
