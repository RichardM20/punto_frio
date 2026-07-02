import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/extensions/currency_extension.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';

/// Mensaje legible cuando [account] no cubre [amountCop] para un egreso.
String insufficientAccountBalanceMessage({
  required FinancialAccountModel account,
  required int amountCop,
}) {
  return 'Saldo insuficiente en «${account.name}»: '
      'disponible ${account.currentBalance.toCOP}, '
      'necesitas ${amountCop.toCOP}.';
}

/// Exige saldo disponible en [account] para debitar [amountCop] desde la UI.
///
/// Lanza [ValidationFailure] si el saldo es menor al monto.
void assertSufficientAccountBalanceForDebit({
  required FinancialAccountModel account,
  required int amountCop,
  String? insufficientBalanceMessage,
}) {
  if (amountCop <= 0) return;
  if (account.currentBalance < amountCop) {
    throw ValidationFailure(
      insufficientBalanceMessage ??
          insufficientAccountBalanceMessage(
            account: account,
            amountCop: amountCop,
          ),
    );
  }
}
