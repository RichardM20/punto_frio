import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Persistencia de cobra diarios en Firestore.
class DailyLendingFirestoreService {
  DailyLendingFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;
  final DailyLoanCalculator _calculator = const DailyLoanCalculator();

  /// Tope de cuotas por préstamo.
  ///
  /// Firestore limita cada transacción a 500 operaciones. Tanto `createLoan`
  /// (préstamo + N cuotas + cuenta + deudor) como `registerPayment` (pago +
  /// cuenta + hasta N cuotas recalculadas + préstamo) escriben ~N + 3 docs en
  /// una sola transacción. Se limita a un año de cuotas diarias para dejar
  /// margen y evitar que la operación falle con mucho volumen en producción.
  static const int maxInstallmentCount = 366;

  CollectionReference<Map<String, dynamic>> get _borrowersCol =>
      _firebaseService.firestore.collection(collectionNameLoanBorrowers);

  CollectionReference<Map<String, dynamic>> get _loansCol =>
      _firebaseService.firestore.collection(collectionNameDailyLoans);

  /// Stream de deudores del tenant, opcionalmente filtrado por operador.
  Stream<List<Map<String, dynamic>>> watchBorrowers({
    required String userId,
    String? operatorUserId,
  }) {
    Query<Map<String, dynamic>> query = _borrowersCol.where(
      'user_id',
      isEqualTo: userId,
    );
    if (operatorUserId != null && operatorUserId.trim().isNotEmpty) {
      query = query.where('operator_user_id', isEqualTo: operatorUserId.trim());
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList(),
    );
  }

  /// Stream de préstamos del tenant, opcionalmente filtrado por operador.
  Stream<List<Map<String, dynamic>>> watchLoans({
    required String userId,
    String? operatorUserId,
    String? borrowerId,
  }) {
    Query<Map<String, dynamic>> query = _loansCol.where(
      'user_id',
      isEqualTo: userId,
    );
    if (operatorUserId != null && operatorUserId.trim().isNotEmpty) {
      query = query.where('operator_user_id', isEqualTo: operatorUserId.trim());
    }
    if (borrowerId != null && borrowerId.trim().isNotEmpty) {
      query = query.where('borrower_id', isEqualTo: borrowerId.trim());
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList(),
    );
  }

  Future<Map<String, dynamic>?> getBorrowerMap({
    required String userId,
    required String borrowerId,
  }) async {
    try {
      final snap = await _borrowersCol.doc(borrowerId).get();
      if (!snap.exists) return null;
      final data = snap.data()!;
      if ((data['user_id'] as String?) != userId) return null;
      return <String, dynamic>{...data, 'id': snap.id};
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  Future<Map<String, dynamic>?> getLoanMap({
    required String userId,
    required String loanId,
  }) async {
    try {
      final snap = await _loansCol.doc(loanId).get();
      if (!snap.exists) return null;
      final data = snap.data()!;
      if ((data['user_id'] as String?) != userId) return null;
      return <String, dynamic>{...data, 'id': snap.id};
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  Future<List<Map<String, dynamic>>> getInstallmentMaps(String loanId) async {
    try {
      final snap = await _loansCol
          .doc(loanId)
          .collection(collectionNameDailyLoanInstallments)
          .orderBy('installment_number')
          .get();
      return snap.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  Future<List<Map<String, dynamic>>> getPaymentMaps(String loanId) async {
    try {
      final snap = await _loansCol
          .doc(loanId)
          .collection(collectionNameDailyLoanPayments)
          .orderBy('created_at', descending: true)
          .get();
      return snap.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Crea deudor de cobra diarios.
  Future<String> createBorrower({
    required String userId,
    required String operatorUserId,
    required String operatorName,
    required CreateLoanBorrowerParams params,
  }) async {
    final trimmedName = params.fullName.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationFailure('El nombre completo es obligatorio.');
    }
    try {
      final ref = _borrowersCol.doc();
      await ref.set({
        'id': ref.id,
        'user_id': userId,
        'operator_user_id': operatorUserId.trim(),
        'operator_name': operatorName.trim(),
        'full_name': trimmedName,
        'address': params.address.trim(),
        'phone': params.phone.trim(),
        if (params.latitude != null) 'latitude': params.latitude,
        if (params.longitude != null) 'longitude': params.longitude,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
      return ref.id;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Actualiza datos de contacto del deudor.
  Future<void> updateBorrower({
    required String userId,
    required String borrowerId,
    required CreateLoanBorrowerParams params,
  }) async {
    final trimmedName = params.fullName.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationFailure('El nombre completo es obligatorio.');
    }
    try {
      final ref = _borrowersCol.doc(borrowerId);
      final snap = await ref.get();
      if (!snap.exists || (snap.data()?['user_id'] as String?) != userId) {
        throw const ValidationFailure('No se encontró el deudor.');
      }
      await ref.update({
        'full_name': trimmedName,
        'address': params.address.trim(),
        'phone': params.phone.trim(),
        if (params.latitude != null && params.longitude != null) ...{
          'latitude': params.latitude,
          'longitude': params.longitude,
        } else ...{
          'latitude': FieldValue.delete(),
          'longitude': FieldValue.delete(),
        },
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Crea préstamo, debita capital de cuenta y persiste plan de cuotas.
  Future<String> createLoan({
    required String userId,
    required String operatorUserId,
    required String operatorName,
    required CreateDailyLoanParams params,
  }) async {
    if (params.principalCop <= 0) {
      throw const ValidationFailure('El monto a prestar debe ser mayor que cero.');
    }
    if (params.installmentCount <= 0) {
      throw const ValidationFailure('Indica al menos una cuota.');
    }
    if (params.installmentCount > maxInstallmentCount) {
      throw const ValidationFailure(
        'El plazo genera demasiadas cuotas (máximo $maxInstallmentCount). '
        'Reduce el plazo o usa una unidad mayor.',
      );
    }
    if (params.termValue <= 0) {
      throw const ValidationFailure('Indica un plazo válido.');
    }

    try {
      return await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final borrowerRef = _borrowersCol.doc(params.borrowerId.trim());
        final borrowerSnap = await transaction.get(borrowerRef);
        if (!borrowerSnap.exists) {
          throw const ValidationFailure('No se encontró el deudor.');
        }
        final borrowerData = borrowerSnap.data()!;
        if ((borrowerData['user_id'] as String?) != userId) {
          throw const ValidationFailure('No se encontró el deudor.');
        }
        final borrowerName =
            (borrowerData['full_name'] as String?)?.trim() ?? 'Deudor';

        final accountRef = FinancialAccountTransactionHelpers.financialAccountDoc(
          fs,
          params.disbursementAccountId,
        );
        final accountSnap = await transaction.get(accountRef);
        if (!accountSnap.exists) {
          throw const ValidationFailure('La cuenta de desembolso no existe.');
        }
        final accountData = accountSnap.data()!;
        if (accountData['is_active'] != true) {
          throw const ValidationFailure('La cuenta de desembolso no está activa.');
        }
        if ((accountData['user_id'] as String?) != userId) {
          throw const ValidationFailure('La cuenta no pertenece a este negocio.');
        }
        final balance = (accountData['current_balance'] as num?)?.toInt() ?? 0;
        if (balance < params.principalCop) {
          throw const ValidationFailure(
            'Saldo insuficiente en la cuenta para desembolsar el préstamo.',
          );
        }
        final accountName = (accountData['name'] as String?)?.trim() ?? 'Cuenta';

        final now = DateTime.now();
        final schedule = _calculator.buildSchedule(
          principalCop: params.principalCop,
          interestRatePercent: params.interestRatePercent,
          termUnit: params.termUnit,
          termValue: params.termValue,
          installmentCount: params.installmentCount,
          startDate: now,
        );

        final loanRef = _loansCol.doc();
        transaction.set(loanRef, {
          'id': loanRef.id,
          'user_id': userId,
          'operator_user_id': operatorUserId.trim(),
          'operator_name': operatorName.trim(),
          'borrower_id': params.borrowerId.trim(),
          'borrower_name': borrowerName,
          'principal_cop': params.principalCop,
          'interest_rate_percent': params.interestRatePercent,
          'interest_mode': DailyLoanInterestMode.fixed.value,
          'term_unit': params.termUnit.value,
          'term_value': params.termValue,
          'installment_count': params.installmentCount,
          'disbursement_account_id': params.disbursementAccountId.trim(),
          'disbursement_account_name': accountName,
          'total_interest_cop': schedule.totalInterestCop,
          'total_due_cop': schedule.totalDueCop,
          'paid_amount_cop': 0,
          'remaining_amount_cop': schedule.totalDueCop,
          'remaining_principal_cop': params.principalCop,
          'accrued_interest_cop': 0,
          'status': DailyLoanStatus.active.value,
          'disbursed_at': Timestamp.fromDate(now),
          'maturity_at': Timestamp.fromDate(schedule.maturityAt),
          'last_accrual_at': Timestamp.fromDate(now),
          'is_schedule_estimated': schedule.isEstimated,
          'amount_input_mode': params.amountInputMode.value,
          'created_at': FieldValue.serverTimestamp(),
        });

        for (final installment in schedule.installments) {
          final instRef = loanRef
              .collection(collectionNameDailyLoanInstallments)
              .doc();
          transaction.set(instRef, {
            'id': instRef.id,
            'installment_number': installment.installmentNumber,
            'due_date': Timestamp.fromDate(installment.dueDate),
            'capital_cop': installment.capitalCop,
            'interest_cop': installment.interestCop,
            'total_cop': installment.totalCop,
            'is_estimated': installment.isEstimated,
          });
        }

        FinancialAccountTransactionHelpers.decrementAccountBalance(
          transaction,
          accountRef,
          params.principalCop,
        );

        transaction.update(borrowerRef, {
          'updated_at': FieldValue.serverTimestamp(),
        });

        return loanRef.id;
      });
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Registra abono: acredita cuenta y actualiza saldos del préstamo.
  Future<void> registerPayment({
    required String userId,
    required RegisterDailyLoanPaymentParams params,
  }) async {
    if (params.amountCop <= 0) {
      throw const ValidationFailure('El monto del abono debe ser mayor que cero.');
    }

    try {
      final installmentMaps = await getInstallmentMaps(params.loanId.trim());
      final installmentIds = installmentMaps
          .map((map) => (map['id'] as String?)?.trim() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final loanRef = _loansCol.doc(params.loanId.trim());
        final loanSnap = await transaction.get(loanRef);
        if (!loanSnap.exists) {
          throw const ValidationFailure('El préstamo no existe.');
        }
        final loanData = loanSnap.data()!;
        if ((loanData['user_id'] as String?) != userId) {
          throw const ValidationFailure('El préstamo no existe.');
        }
        if (DailyLoanStatus.fromString(loanData['status'] as String?) !=
            DailyLoanStatus.active) {
          throw const ValidationFailure('Este préstamo ya está liquidado.');
        }

        final interestMode = DailyLoanInterestMode.fromString(
          loanData['interest_mode'] as String?,
        );
        final rate =
            (loanData['interest_rate_percent'] as num?)?.toDouble() ?? 0;
        var remainingPrincipal =
            (loanData['remaining_principal_cop'] as num?)?.toInt() ??
            (loanData['principal_cop'] as num?)?.toInt() ??
            0;
        var accruedInterest =
            (loanData['accrued_interest_cop'] as num?)?.toInt() ?? 0;
        final paidBefore = (loanData['paid_amount_cop'] as num?)?.toInt() ?? 0;
        final totalDue = (loanData['total_due_cop'] as num?)?.toInt() ?? 0;
        final amountInputMode = DailyLoanAmountInputMode.fromString(
          loanData['amount_input_mode'] as String?,
        );
        final hideInterestBreakdown =
            amountInputMode == DailyLoanAmountInputMode.totalDue;

        final installmentSnaps = await Future.wait(
          installmentIds.map(
            (id) => transaction.get(
              loanRef.collection(collectionNameDailyLoanInstallments).doc(id),
            ),
          ),
        );
        final installments = installmentSnaps
            .where((snap) => snap.exists)
            .map(
              (snap) => DailyLoanInstallmentModel.fromMap(
                snap.data()!,
                snap.id,
              ),
            )
            .toList();

        final lastAccrualAt =
            dateTimeFromFirestoreField(loanData['last_accrual_at']) ??
            dateTimeFromFirestoreField(loanData['disbursed_at']) ??
            DateTime.now();
        final now = DateTime.now();

        if (interestMode == DailyLoanInterestMode.variable) {
          final elapsedDays = now.difference(lastAccrualAt).inDays;
          if (elapsedDays > 0 && remainingPrincipal > 0) {
            accruedInterest += DailyLoanCalculator.variableAccruedInterestCop(
              principalBalanceCop: remainingPrincipal,
              interestRatePercent: rate,
              elapsedDays: elapsedDays,
            );
          }
        }

        final maxCollectible = interestMode == DailyLoanInterestMode.variable
            ? remainingPrincipal + accruedInterest
            : (loanData['remaining_amount_cop'] as num?)?.toInt() ?? 0;

        if (params.amountCop > maxCollectible) {
          throw const ValidationFailure(
            'El abono supera el saldo pendiente del préstamo.',
          );
        }

        final allocation = _calculator.allocatePayment(
          amountCop: params.amountCop,
          accruedInterestCop: accruedInterest,
          remainingPrincipalCop: remainingPrincipal,
        );

        final accountRef =
            await FinancialAccountTransactionHelpers.assertAccountReadableForSaleCredit(
              transaction: transaction,
              fs: fs,
              split: params.split,
              userId: userId,
            );

        final paymentRef = loanRef
            .collection(collectionNameDailyLoanPayments)
            .doc();
        transaction.set(paymentRef, {
          'id': paymentRef.id,
          'amount_cop': params.amountCop,
          'capital_cop': allocation.capitalPaidCop,
          'interest_cop': allocation.interestPaidCop,
          'payment_method': params.split.paymentMethod,
          'payment_method_label': params.split.paymentMethodLabel,
          'financial_account_id': params.split.financialAccountId,
          'financial_account_name': params.split.financialAccountName,
          'created_at': FieldValue.serverTimestamp(),
          ...firestoreShiftIdFields(params.shiftId),
        });

        FinancialAccountTransactionHelpers.incrementAccountBalance(
          transaction,
          accountRef,
          params.amountCop,
        );

        accruedInterest -= allocation.interestPaidCop;
        remainingPrincipal -= allocation.capitalPaidCop;
        final newPaid = paidBefore + params.amountCop;
        final newRemaining = (totalDue - newPaid).clamp(0, totalDue);
        final isPaid =
            remainingPrincipal <= 0 &&
            accruedInterest <= 0 &&
            newRemaining <= 0;

        if (!isPaid && newRemaining > 0) {
          final installmentUpdates = buildPendingInstallmentAmountUpdates(
            installments: installments,
            paidAmountCop: newPaid,
            remainingAmountCop: newRemaining,
            hideInterestBreakdown: hideInterestBreakdown,
          );
          for (final update in installmentUpdates) {
            final installmentRef = loanRef
                .collection(collectionNameDailyLoanInstallments)
                .doc(update.installmentId);
            transaction.update(installmentRef, {
              'capital_cop': update.capitalCop,
              'interest_cop': update.interestCop,
              'total_cop': update.totalCop,
            });
          }
        }

        transaction.update(loanRef, {
          'paid_amount_cop': newPaid,
          'remaining_amount_cop': isPaid ? 0 : newRemaining,
          'remaining_principal_cop': remainingPrincipal,
          'accrued_interest_cop': accruedInterest,
          'last_accrual_at': Timestamp.fromDate(now),
          if (isPaid) 'status': DailyLoanStatus.paid.value,
          'payment_document_ids': FieldValue.arrayUnion([paymentRef.id]),
        });
      });
    } catch (e, stack) {
      if (e is AppFailure) rethrow;
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
