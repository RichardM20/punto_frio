import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';

import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/models/financial/financial_account_model.dart';

/// Un tramo de cobro o pago contra una cuenta financiera (monto en COP).
///
/// Se persiste en Firestore: subcolección `payment_splits` bajo cada venta/compra (un doc por
/// tramo, campo `sort_order`), o en documentos antiguos como array `payment_splits` en el padre.
/// Con hasta **dos** tramos se soporta pago mixto (efectivo + banco); la suma debe
/// coincidir con el total del documento.
class PaymentSplit {
  /// Crea un tramo con cuenta, monto y método persistidos.
  const PaymentSplit({
    required this.financialAccountId,
    required this.financialAccountName,
    required this.amountCop,
    required this.paymentMethod,
    required this.paymentMethodLabel,
  });

  /// Id del documento en `financial_accounts`.
  final String financialAccountId;

  /// Nombre denormalizado para historial y UI.
  final String financialAccountName;

  /// Monto del tramo en pesos COP (> 0).
  final int amountCop;

  /// Código de método (`AccountType.value`, p. ej. `cash`, `bank`).
  final String paymentMethod;

  /// Etiqueta legible del método de pago.
  final String paymentMethodLabel;

  /// Mapa listo para un elemento de `payment_splits` en Firestore.
  Map<String, dynamic> toFirestoreMap() => {
    'financial_account_id': financialAccountId,
    'financial_account_name': financialAccountName,
    'amount_cop': amountCop,
    'payment_method': paymentMethod,
    'payment_method_label': paymentMethodLabel,
  };

  /// Parsea un elemento de `payment_splits` desde Firestore.
  factory PaymentSplit.fromMap(Map<String, dynamic> m) {
    return PaymentSplit(
      financialAccountId: (m['financial_account_id'] as String? ?? '').trim(),
      financialAccountName: m['financial_account_name'] as String? ?? '',
      amountCop: (m['amount_cop'] as num?)?.toInt() ?? 0,
      paymentMethod: m['payment_method'] as String? ?? '',
      paymentMethodLabel: m['payment_method_label'] as String? ?? '',
    );
  }

  /// Copia con campos opcionales reemplazados (p. ej. ajuste de monto en UI).
  PaymentSplit copyWith({
    String? financialAccountId,
    String? financialAccountName,
    int? amountCop,
    String? paymentMethod,
    String? paymentMethodLabel,
  }) {
    return PaymentSplit(
      financialAccountId: financialAccountId ?? this.financialAccountId,
      financialAccountName: financialAccountName ?? this.financialAccountName,
      amountCop: amountCop ?? this.amountCop,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentMethodLabel: paymentMethodLabel ?? this.paymentMethodLabel,
    );
  }

  /// Si ya hay exactamente un tramo, devuelve el [AccountType] obligatorio para el segundo
  /// (pago mixto: el opuesto al primero). Si no aplica, devuelve null.
  static AccountType? lockedTypeForSecondSplit(List<PaymentSplit> splits) {
    if (splits.length != 1) return null;
    final first = AccountType.fromValue(splits.first.paymentMethod);
    return first == AccountType.cash ? AccountType.bank : AccountType.cash;
  }

  /// Ids de cuenta financiera ya usados en tramos (excluir al añadir otro tramo).
  static Set<String> usedFinancialAccountIds(Iterable<PaymentSplit> splits) {
    return splits.map((s) => s.financialAccountId).toSet();
  }

  /// Construye un tramo desde una cuenta del catálogo y un monto capturado en UI.
  ///
  /// [paymentMethod] / [paymentMethodLabel] se toman del [account.accountType].
  factory PaymentSplit.fromAccount({
    required FinancialAccountModel account,
    required int amountCop,
  }) {
    return PaymentSplit(
      financialAccountId: account.id,
      financialAccountName: account.name,
      amountCop: amountCop,
      paymentMethod: account.accountType.value,
      paymentMethodLabel: account.accountType.displayName,
    );
  }

  /// Lee `payment_splits` o, si falta, un único tramo desde campos legacy del documento.
  ///
  /// [amountFallback] es el total del documento (`total` en venta, `total_cost` en compra)
  /// para documentos antiguos sin array.
  static List<PaymentSplit> listFromFirestoreData(
    Map<String, dynamic> data, {
    required int amountFallback,
  }) {
    final raw = data['payment_splits'];
    if (raw is List && raw.isNotEmpty) {
      final out = <PaymentSplit>[];
      for (final e in raw) {
        if (e is Map<String, dynamic>) {
          out.add(PaymentSplit.fromMap(e));
        } else if (e is Map) {
          out.add(PaymentSplit.fromMap(Map<String, dynamic>.from(e)));
        }
      }
      if (out.isNotEmpty) {
        return out;
      }
    }

    final id = (data['financial_account_id'] as String? ?? '').trim();
    if (id.isEmpty) {
      return const [];
    }
    return [
      PaymentSplit(
        financialAccountId: id,
        financialAccountName: data['financial_account_name'] as String? ?? '',
        amountCop: amountFallback,
        paymentMethod: data['payment_method'] as String? ?? AccountType.cash.value,
        paymentMethodLabel:
            data['payment_method_label'] as String? ??
            AccountType.cash.displayName,
      ),
    ];
  }

  /// Valida tramos para **venta** (POS o ledger consolidado): 1 o 2 ítems;
  /// si hay dos, deben ser efectivo + banco.
  ///
  /// Tramos generados por [consolidateSplitsForSaleLedger] (cierre de fiado) deben
  /// consolidarse antes de llamar a este método.
  static void validateForSale({required List<PaymentSplit> splits}) {
    _validateCore(splits: splits);
  }

  /// Valida tramos para **compra**: mismas reglas que venta respecto a cantidad y tipos.
  ///
  /// El saldo por cuenta se valida en la transacción Firestore.
  static void validateForPurchase({
    required List<PaymentSplit> splits,
    required int totalCost,
  }) {
    _validateCore(splits: splits, expectedSumIfMustMatch: totalCost);
  }

  static void _validateCore({
    required List<PaymentSplit> splits,
    int? expectedSumIfMustMatch,
  }) {
    if (splits.isEmpty) {
      throw const ValidationFailure('Agrega al menos un método de pago.');
    }
    if (splits.length > 2) {
      throw const ValidationFailure(
        'Solo se permiten uno o dos métodos de pago por operación.',
      );
    }

    final ids = <String>{};
    for (final s in splits) {
      if (s.financialAccountId.trim().isEmpty) {
        throw const ValidationFailure('Cada tramo debe tener una cuenta válida.');
      }
      if (s.amountCop <= 0) {
        throw const ValidationFailure('Cada monto debe ser mayor a cero.');
      }
      if (!ids.add(s.financialAccountId)) {
        throw const ValidationFailure(
          'No puedes usar la misma cuenta en más de un tramo.',
        );
      }
    }

    if (expectedSumIfMustMatch != null) {
      final sum = splits.fold<int>(0, (a, s) => a + s.amountCop);
      if (sum != expectedSumIfMustMatch) {
        throw ValidationFailure(
          'La suma de pagos ($sum) debe ser igual al total ($expectedSumIfMustMatch).',
        );
      }
    }

    if (splits.length == 2) {
      final types = splits
          .map((s) => AccountType.fromValue(s.paymentMethod))
          .toSet();
      final hasCash = types.contains(AccountType.cash);
      final hasBank = types.contains(AccountType.bank);
      if (!hasCash || !hasBank) {
        throw const ValidationFailure(
          'Con dos tramos de pago, uno debe ser efectivo y otro cuenta bancaria.',
        );
      }
    }
  }
}
