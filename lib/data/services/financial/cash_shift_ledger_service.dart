import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Agrega movimientos con [shift_id] para arqueo y resumen del turno.
class CashShiftLedgerService {
  CashShiftLedgerService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  /// Construye líneas por cuenta y totales KPI del turno [shiftId].
  Future<CashShiftLedgerSummary> buildShiftLedger({
    required String userId,
    required String shiftId,
    required Map<String, int> openingBalances,
    required Map<String, String> accountNames,
  }) async {
    final linesByAccount = <String, List<CashShiftLedgerLine>>{};
    var salesTotalCop = 0;
    var expensesTotalCop = 0;

    void addLine(String accountId, CashShiftLedgerLine line) {
      linesByAccount.putIfAbsent(accountId, () => []).add(line);
    }

    for (final entry in openingBalances.entries) {
      addLine(
        entry.key,
        CashShiftLedgerLine(
          label: 'Apertura',
          signedAmountCop: entry.value,
        ),
      );
    }

    final fs = _firebaseService.firestore;

    final salesSnap = await fs
        .collection(collectionNameSales)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in salesSnap.docs) {
      final data = doc.data();
      final total = (data['total'] as num?)?.toInt() ?? 0;
      salesTotalCop += total;
      final splits = await _readPaymentSplits(
        parentRef: doc.reference,
        parentData: data,
        amountFallback: total,
      );
      for (final split in splits) {
        addLine(
          split.financialAccountId,
          CashShiftLedgerLine(
            label: '+ Ventas',
            signedAmountCop: split.amountCop,
          ),
        );
      }
    }

    final purchasesSnap = await fs
        .collection(collectionNamePurchases)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in purchasesSnap.docs) {
      final data = doc.data();
      final total = (data['total_cost'] as num?)?.toInt() ?? 0;
      expensesTotalCop += total;
      final splits = await _readPaymentSplits(
        parentRef: doc.reference,
        parentData: data,
        amountFallback: total,
      );
      for (final split in splits) {
        addLine(
          split.financialAccountId,
          CashShiftLedgerLine(
            label: '- Compras',
            signedAmountCop: -split.amountCop,
          ),
        );
      }
    }

    final transfersSnap = await fs
        .collection(collectionNameBalanceTransfers)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in transfersSnap.docs) {
      final data = doc.data();
      final note = (data['note'] as String? ?? '').trim();
      // El fondo de apertura ya está en opening_balances como línea «Apertura».
      if (note == 'Fondo de apertura de turno') continue;

      final amount = (data['amount_cop'] as num?)?.toInt() ?? 0;
      final fromId = (data['from_account_id'] as String? ?? '').trim();
      final toId = (data['to_account_id'] as String? ?? '').trim();
      if (fromId.isNotEmpty) {
        addLine(
          fromId,
          CashShiftLedgerLine(
            label: '- Transferencia saliente',
            signedAmountCop: -amount,
          ),
        );
      }
      if (toId.isNotEmpty) {
        addLine(
          toId,
          CashShiftLedgerLine(
            label: '+ Transferencia entrante',
            signedAmountCop: amount,
          ),
        );
      }
    }

    final creditsSnap = await fs
        .collection(collectionNameAccountBalanceCredits)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in creditsSnap.docs) {
      final data = doc.data();
      final accountId = (data['account_id'] as String? ?? '').trim();
      final amount = (data['amount_cop'] as num?)?.toInt() ?? 0;
      if (accountId.isEmpty) continue;
      addLine(
        accountId,
        CashShiftLedgerLine(
          label: '+ Ingreso de saldo',
          signedAmountCop: amount,
        ),
      );
    }

    final expensesSnap = await fs
        .collection(collectionNameOperationalExpenses)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in expensesSnap.docs) {
      final data = doc.data();
      final accountId = (data['financial_account_id'] as String? ?? '').trim();
      final amount = (data['amount_cop'] as num?)?.toInt() ?? 0;
      if (accountId.isEmpty) continue;
      expensesTotalCop += amount;
      addLine(
        accountId,
        CashShiftLedgerLine(
          label: '- Gasto operativo',
          signedAmountCop: -amount,
        ),
      );
    }

    final withdrawalsSnap = await fs
        .collection(collectionNameOwnerProfitWithdrawals)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in withdrawalsSnap.docs) {
      final data = doc.data();
      final accountId =
          (data['financial_account_id'] as String? ?? '').trim();
      final amount = (data['amount_cop'] as num?)?.toInt() ?? 0;
      if (accountId.isEmpty) continue;
      expensesTotalCop += amount;
      addLine(
        accountId,
        CashShiftLedgerLine(
          label: '- Retiro ganancia dueño',
          signedAmountCop: -amount,
        ),
      );
    }

    final debtPaymentsSnap = await fs
        .collectionGroup(collectionNameDebtPayments)
        .where('shift_id', isEqualTo: shiftId)
        .get();
    for (final doc in debtPaymentsSnap.docs) {
      final data = doc.data();
      final accountId =
          (data['financial_account_id'] as String? ?? '').trim();
      final amount = (data['amount_cop'] as num?)?.toInt() ?? 0;
      if (accountId.isEmpty) continue;
      addLine(
        accountId,
        CashShiftLedgerLine(
          label: '+ Abono fiado',
          signedAmountCop: amount,
        ),
      );
    }

    final supplierPaymentsSnap = await fs
        .collectionGroup(collectionNameSupplierBalanceMovements)
        .where('shift_id', isEqualTo: shiftId)
        .where('movement_type', isEqualTo: SupplierMovementType.payment.value)
        .get();
    for (final doc in supplierPaymentsSnap.docs) {
      final data = doc.data();
      final accountId =
          (data['financial_account_id'] as String? ?? '').trim();
      final amount = (data['amount_cop'] as num?)?.toInt() ?? 0;
      if (accountId.isEmpty) continue;
      expensesTotalCop += amount;
      addLine(
        accountId,
        CashShiftLedgerLine(
          label: '- Pago proveedor',
          signedAmountCop: -amount,
        ),
      );
    }

    final accountIds = <String>{
      ...openingBalances.keys,
      ...linesByAccount.keys,
    };

    final ledgers = accountIds.map((accountId) {
      return CashShiftAccountLedger(
        accountId: accountId,
        accountName: accountNames[accountId] ?? 'Cuenta',
        lines: List<CashShiftLedgerLine>.from(
          linesByAccount[accountId] ?? const [],
        ),
      );
    }).toList()
      ..sort((a, b) => a.accountName.compareTo(b.accountName));

    return CashShiftLedgerSummary(
      accountLedgers: ledgers,
      salesTotalCop: salesTotalCop,
      expensesTotalCop: expensesTotalCop,
    );
  }

  /// Ventas del turno agrupadas por cuenta y etiqueta de método de pago.
  Future<CashShiftSalesPaymentBreakdown> buildSalesPaymentBreakdown({
    required String userId,
    required String shiftId,
    required Map<String, String> accountNames,
  }) async {
    final byAccountName = <String, int>{};
    final byPaymentMethodLabel = <String, int>{};

    final salesSnap = await _firebaseService.firestore
        .collection(collectionNameSales)
        .where('user_id', isEqualTo: userId)
        .where('shift_id', isEqualTo: shiftId)
        .get();

    for (final doc in salesSnap.docs) {
      final data = doc.data();
      final total = (data['total'] as num?)?.toInt() ?? 0;
      final splits = await _readPaymentSplits(
        parentRef: doc.reference,
        parentData: data,
        amountFallback: total,
      );
      for (final split in splits) {
        final accountName =
            accountNames[split.financialAccountId] ?? 'Cuenta';
        byAccountName[accountName] =
            (byAccountName[accountName] ?? 0) + split.amountCop;

        final methodLabel = split.paymentMethodLabel.trim().isNotEmpty
            ? split.paymentMethodLabel.trim()
            : 'Otro';
        byPaymentMethodLabel[methodLabel] =
            (byPaymentMethodLabel[methodLabel] ?? 0) + split.amountCop;
      }
    }

    return CashShiftSalesPaymentBreakdown(
      byAccountName: byAccountName,
      byPaymentMethodLabel: byPaymentMethodLabel,
    );
  }

  Future<List<PaymentSplit>> _readPaymentSplits({
    required DocumentReference<Map<String, dynamic>> parentRef,
    required Map<String, dynamic> parentData,
    required int amountFallback,
  }) async {
    final sub = await parentRef
        .collection(collectionNamePaymentSplits)
        .orderBy('sort_order')
        .get();
    if (sub.docs.isNotEmpty) {
      return sub.docs.map((d) => PaymentSplit.fromMap(d.data())).toList();
    }
    return PaymentSplit.listFromFirestoreData(
      parentData,
      amountFallback: amountFallback,
    );
  }
}
