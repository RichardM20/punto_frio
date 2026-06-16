import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Longitud máxima de [TransferBalanceParams.performedByName] tras `trim` (Firestore / abuso).
const int kBalanceTransferPerformedByNameMaxLength = 120;

/// Longitud máxima de [CreditAccountBalanceParams.note] tras `trim`.
const int kAccountBalanceCreditNoteMaxLength = 500;

/// Acceso de bajo nivel a la colección [collectionNameFinancialAccounts].
///
/// No devuelve modelos de dominio: mapas y transacciones para que el repositorio mapee
/// y exponga casos de uso a la UI.
class FinancialFirestoreService {
  /// Construye el servicio con la instancia compartida de [FirebaseService].
  ///
  /// Parámetros:
  /// [firebaseService] - Provee [firestore] y [FirebaseService.runTransaction].
  FinancialFirestoreService({required FirebaseService firebaseService})
    : _firebaseService = firebaseService;

  final FirebaseService _firebaseService;

  /// Si el documento tiene `user_id` no vacío, debe coincidir con [userId].
  static void _assertAccountOwnedByUser(
    Map<String, dynamic> data,
    String userId,
  ) {
    final owner = data['user_id'] as String?;
    if (owner != null && owner.isNotEmpty && owner != userId) {
      throw const ValidationFailure('Esta cuenta pertenece a otro usuario.');
    }
  }

  /// Stream de cuentas con `is_active == true`.
  ///
  /// Cada emisión es la lista actual de documentos que cumplen el filtro. Cada mapa contiene
  /// los campos del documento en Firestore **más** la clave `'id'` con el id del documento
  /// (para que el repositorio construya entidades sin depender de un campo `id` interno).
  ///
  /// Retorna: [Stream] reactivo ante altas, bajas lógicas (`is_active`) o cambios de saldo.
  ///
  /// [userId] - Solo documentos con `user_id` igual (aislamiento por usuario de Firebase Auth).
  ///
  /// Nota: No ordena resultados; la UI puede ordenar por nombre o tipo.
  /// Puede requerir índice compuesto en Firestore: `user_id` + `is_active`.
  Stream<List<Map<String, dynamic>>> watchActiveAccounts(String userId) {
    return _firebaseService.firestore
        .collection(collectionNameFinancialAccounts)
        .where('user_id', isEqualTo: userId)
        .where('is_active', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return <String, dynamic>{...data, 'id': doc.id};
          }).toList(),
        );
  }

  /// Crea un documento nuevo de cuenta con saldo inicial.
  ///
  /// Parámetros:
  /// [name] - Etiqueta visible (ej. "Caja 1", "Nequi").
  /// [accountType] - Determina `account_type` en Firestore ([AccountType.value]).
  /// [initialBalance] - Saldo en COP; por defecto 0.
  ///
  /// Retorna: [Future] al completar el `set`.
  ///
  /// Persiste: `user_id`, `name`, `account_type`, `current_balance`, `is_active: true`,
  /// `created_at` y `updated_at` con [FieldValue.serverTimestamp].
  ///
  /// Solo [AccountType.cash] puede marcarse como caja mayor.
  static void _assertCajaMayorAllowed({
    required AccountType accountType,
    required bool isCajaMayor,
  }) {
    if (isCajaMayor && accountType != AccountType.cash) {
      throw const ValidationFailure(
        'Solo una cuenta de efectivo puede ser caja mayor.',
      );
    }
  }

  /// Quita `is_caja_mayor` en otras cuentas activas del mismo [userId].
  Future<void> _clearOtherCajaMayorInTransaction({
    required Transaction transaction,
    required String userId,
    String? exceptAccountId,
  }) async {
    final preSnap = await _firebaseService.firestore
        .collection(collectionNameFinancialAccounts)
        .where('user_id', isEqualTo: userId)
        .where('is_active', isEqualTo: true)
        .where('is_caja_mayor', isEqualTo: true)
        .get();
    for (final doc in preSnap.docs) {
      if (doc.id == exceptAccountId) continue;
      final fresh = await transaction.get(doc.reference);
      final data = fresh.data();
      if (data != null && data['is_caja_mayor'] == true) {
        transaction.update(doc.reference, {
          'is_caja_mayor': false,
          'updated_at': FieldValue.serverTimestamp(),
        });
      }
    }
  }

  /// Lanza [AppFailure] mapeado ante error de red o permisos.
  Future<void> createAccount({
    required String userId,
    required String name,
    required AccountType accountType,
    int initialBalance = 0,
    bool isCajaMayor = false,
  }) async {
    _assertCajaMayorAllowed(
      accountType: accountType,
      isCajaMayor: isCajaMayor,
    );
    try {
      final coll = _firebaseService.firestore.collection(
        collectionNameFinancialAccounts,
      );
      if (isCajaMayor) {
        await _firebaseService.runTransaction((transaction) async {
          await _clearOtherCajaMayorInTransaction(
            transaction: transaction,
            userId: userId,
          );
          final ref = coll.doc();
          transaction.set(ref, {
            'user_id': userId,
            'name': name,
            'account_type': accountType.value,
            'current_balance': initialBalance,
            'is_active': true,
            'is_caja_mayor': true,
            'created_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          });
        });
        return;
      }
      final ref = coll.doc();
      await ref.set({
        'user_id': userId,
        'name': name,
        'account_type': accountType.value,
        'current_balance': initialBalance,
        'is_active': true,
        'is_caja_mayor': false,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Actualiza nombre y flag caja mayor de una cuenta activa.
  ///
  /// Si [isCajaMayor] es true, desmarca otras cuentas activas del mismo usuario.
  Future<void> updateAccount({
    required String userId,
    required String accountId,
    required String name,
    required bool isCajaMayor,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ValidationFailure('Indica un nombre para la cuenta.');
    }
    try {
      await _firebaseService.runTransaction((transaction) async {
        final ref = _firebaseService.firestore
            .collection(collectionNameFinancialAccounts)
            .doc(accountId);
        final snap = await transaction.get(ref);
        if (!snap.exists) {
          throw const ValidationFailure('La cuenta no existe.');
        }
        final data = snap.data()!;
        _assertAccountOwnedByUser(data, userId);
        if (data['is_active'] != true) {
          throw const ValidationFailure('La cuenta ya no está activa.');
        }
        final accountType = AccountType.fromValue(
          data['account_type'] as String? ?? 'cash',
        );
        _assertCajaMayorAllowed(
          accountType: accountType,
          isCajaMayor: isCajaMayor,
        );
        if (isCajaMayor) {
          await _clearOtherCajaMayorInTransaction(
            transaction: transaction,
            userId: userId,
            exceptAccountId: accountId,
          );
        }
        transaction.update(ref, {
          'name': trimmedName,
          'is_caja_mayor': isCajaMayor,
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Marca la cuenta origen como inactiva y pone su saldo en 0.
  ///
  /// Si el saldo actual es **mayor que 0**, es obligatorio indicar [transferToAccountId]:
  /// en la misma transacción se incrementa `current_balance` de la cuenta destino en ese monto
  /// y luego se pone a 0 el origen. Si el saldo es 0, [transferToAccountId] puede ser null.
  ///
  /// Parámetros:
  /// [fromAccountId] - Id del documento a desactivar.
  /// [transferToAccountId] - Id de cuenta destino activa cuando hay saldo a transferir.
  ///
  /// Retorna: [Future] al confirmar la transacción.
  ///
  /// Lanza [ValidationFailure] si:
  /// - Origen no existe o ya inactivo; saldo > 0 sin destino; destino igual al origen;
  ///   destino inexistente o inactivo.
  ///
  /// [userId] - Debe coincidir con `user_id` de origen y destino cuando existan (no cruzar usuarios).
  ///
  /// Lanza otros [AppFailure] vía [FailureMapper] para errores de Firestore.
  Future<void> deactivateAccount({
    required String userId,
    required String fromAccountId,
    String? transferToAccountId,
  }) async {
    try {
      await _firebaseService.runTransaction((transaction) async {
        final col = _firebaseService.firestore.collection(
          collectionNameFinancialAccounts,
        );
        final fromRef = col.doc(fromAccountId);
        final fromSnap = await transaction.get(fromRef);

        if (!fromSnap.exists) {
          throw const ValidationFailure('La cuenta a eliminar no existe.');
        }
        final fromData = fromSnap.data()!;
        if (fromData['is_active'] != true) {
          throw const ValidationFailure('La cuenta ya está inactiva.');
        }
        _assertAccountOwnedByUser(fromData, userId);

        final balance = (fromData['current_balance'] as num?)?.toInt() ?? 0;

        if (balance > 0) {
          final toId = transferToAccountId;
          if (toId == null || toId.isEmpty) {
            throw const ValidationFailure(
              'Indica una cuenta destino para transferir el saldo.',
            );
          }
          if (toId == fromAccountId) {
            throw const ValidationFailure(
              'La cuenta destino debe ser distinta.',
            );
          }
          final toRef = col.doc(toId);
          final toSnap = await transaction.get(toRef);
          if (!toSnap.exists) {
            throw const ValidationFailure('La cuenta destino no existe.');
          }
          final toData = toSnap.data()!;
          if (toData['is_active'] != true) {
            throw const ValidationFailure('La cuenta destino no está activa.');
          }
          _assertAccountOwnedByUser(toData, userId);
          transaction.update(toRef, {
            'current_balance': FieldValue.increment(balance),
            'updated_at': FieldValue.serverTimestamp(),
          });
        }

        transaction.update(fromRef, {
          'current_balance': 0,
          'is_active': false,
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } on ValidationFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Mueve [TransferBalanceParams.amountCop] del origen al destino en `financial_accounts`.
  ///
  /// Orden en **una** transacción Firestore: lee origen y destino; valida existencia,
  /// `is_active`, propiedad de [TransferBalanceParams.userId] y saldo suficiente;
  /// aplica `FieldValue.increment` opuesto en cada cuenta y `updated_at`;
  /// escribe un documento nuevo en [collectionNameBalanceTransfers] con `user_id`,
  /// ids y montos, `performed_by_name` (ya normalizado con `trim`), `created_at`,
  /// `note` opcional y nombres de cuenta tomados de los snapshots para listados.
  ///
  /// Si falla cualquier validación, no se confirma ni saldo ni registro (rollback conjunto).
  ///
  /// Parámetros:
  /// [params] - Incluye cuentas, monto COP, usuario dueño y nombre de quien registra el movimiento.
  ///
  /// Retorna: [Future] al completar el commit transaccional.
  ///
  /// Lanza [ValidationFailure] si cuentas inválidas, origen = destino, monto `<= 0`,
  /// saldo insuficiente, [TransferBalanceParams.performedByName] vacío o excede
  /// [kBalanceTransferPerformedByNameMaxLength].
  ///
  /// Lanza otros [AppFailure] vía [FailureMapper] para errores de red o reglas de Firestore.
  Future<void> transferBalance(TransferBalanceParams params) async {
    final fromId = params.fromAccountId.trim();
    final toId = params.toAccountId.trim();
    if (fromId.isEmpty || toId.isEmpty) {
      throw const ValidationFailure('Selecciona cuenta origen y destino.');
    }
    if (fromId == toId) {
      throw const ValidationFailure(
        'La cuenta destino debe ser distinta al origen.',
      );
    }
    if (params.amountCop <= 0) {
      throw const ValidationFailure('El monto debe ser mayor que cero.');
    }
    final performedBy = params.performedByName.trim();
    if (performedBy.isEmpty) {
      throw const ValidationFailure(
        'Indica el nombre de quien registra la transferencia.',
      );
    }
    if (performedBy.length > kBalanceTransferPerformedByNameMaxLength) {
      throw ValidationFailure(
        'El nombre no puede superar $kBalanceTransferPerformedByNameMaxLength caracteres.',
      );
    }
    final noteTrimmed = params.note?.trim();
    final noteToStore = (noteTrimmed != null && noteTrimmed.isNotEmpty)
        ? noteTrimmed
        : null;

    try {
      await _firebaseService.runTransaction((transaction) async {
        final accountsCol = _firebaseService.firestore.collection(
          collectionNameFinancialAccounts,
        );
        final transfersCol = _firebaseService.firestore.collection(
          collectionNameBalanceTransfers,
        );

        final fromRef = accountsCol.doc(fromId);
        final toRef = accountsCol.doc(toId);
        final fromSnap = await transaction.get(fromRef);
        final toSnap = await transaction.get(toRef);

        if (!fromSnap.exists) {
          throw const ValidationFailure('La cuenta origen no existe.');
        }
        if (!toSnap.exists) {
          throw const ValidationFailure('La cuenta destino no existe.');
        }

        final fromData = fromSnap.data()!;
        final toData = toSnap.data()!;

        if (fromData['is_active'] != true) {
          throw const ValidationFailure('La cuenta origen no está activa.');
        }
        if (toData['is_active'] != true) {
          throw const ValidationFailure('La cuenta destino no está activa.');
        }

        _assertAccountOwnedByUser(fromData, params.userId);
        _assertAccountOwnedByUser(toData, params.userId);

        final balance = (fromData['current_balance'] as num?)?.toInt() ?? 0;
        if (balance < params.amountCop) {
          throw const ValidationFailure(
            'Saldo insuficiente en la cuenta origen.',
          );
        }

        final fromName = (fromData['name'] as String?)?.trim() ?? '';
        final toName = (toData['name'] as String?)?.trim() ?? '';

        transaction.update(fromRef, {
          'current_balance': FieldValue.increment(-params.amountCop),
          'updated_at': FieldValue.serverTimestamp(),
        });
        transaction.update(toRef, {
          'current_balance': FieldValue.increment(params.amountCop),
          'updated_at': FieldValue.serverTimestamp(),
        });

        final transferRef = transfersCol.doc();
        final transferPayload = <String, dynamic>{
          'user_id': params.userId,
          'from_account_id': fromId,
          'to_account_id': toId,
          'amount_cop': params.amountCop,
          'performed_by_name': performedBy,
          'created_at': FieldValue.serverTimestamp(),
          'from_account_name': fromName,
          'to_account_name': toName,
        };
        if (noteToStore != null) {
          transferPayload['note'] = noteToStore;
        }
        transferPayload.addAll(firestoreShiftIdFields(params.shiftId));
        transaction.set(transferRef, transferPayload);
      });
    } on ValidationFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Consulta transferencias de saldo del usuario, ordenadas por creación descendente.
  ///
  /// Retorna mapas con `id` inyectado para que el repositorio construya
  /// [BalanceTransferRecord] con `fromMap` sin acoplar la UI a Firestore.
  ///
  /// [userId] - Dueño de los documentos en `balance_transfers`.
  /// [limit] - Máximo de documentos a leer para historial.
  ///
  /// Lanza [AppFailure] vía [FailureMapper] para errores de red/permisos/query.
  Future<List<Map<String, dynamic>>> getBalanceTransfers({
    required String userId,
    int limit = 100,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameBalanceTransfers)
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Acredita [CreditAccountBalanceParams.amountCop] en una cuenta activa y persiste
  /// un documento en [collectionNameAccountBalanceCredits] en la **misma** transacción.
  ///
  /// Valida monto `> 0`, cuenta existente, `is_active`, propiedad de [CreditAccountBalanceParams.userId],
  /// [performedByName] no vacío (≤ [kBalanceTransferPerformedByNameMaxLength]) y
  /// [note] no vacío (≤ [kAccountBalanceCreditNoteMaxLength]).
  ///
  /// Lanza [ValidationFailure] si alguna comprobación falla; [AppFailure] vía [FailureMapper] en otro caso.
  Future<void> creditAccountBalance(CreditAccountBalanceParams params) async {
    final accountId = params.accountId.trim();
    if (accountId.isEmpty) {
      throw const ValidationFailure('Selecciona una cuenta.');
    }
    if (params.amountCop <= 0) {
      throw const ValidationFailure('El monto debe ser mayor que cero.');
    }
    final performedBy = params.performedByName.trim();
    if (performedBy.isEmpty) {
      throw const ValidationFailure(
        'Indica el nombre de quien registra el ingreso.',
      );
    }
    if (performedBy.length > kBalanceTransferPerformedByNameMaxLength) {
      throw ValidationFailure(
        'El nombre no puede superar $kBalanceTransferPerformedByNameMaxLength caracteres.',
      );
    }
    final noteTrimmed = params.note.trim();
    if (noteTrimmed.isEmpty) {
      throw const ValidationFailure(
        'Escribe una nota que explique el motivo del ingreso.',
      );
    }
    if (noteTrimmed.length > kAccountBalanceCreditNoteMaxLength) {
      throw ValidationFailure(
        'La nota no puede superar $kAccountBalanceCreditNoteMaxLength caracteres.',
      );
    }

    try {
      await _firebaseService.runTransaction((transaction) async {
        final accountsCol = _firebaseService.firestore.collection(
          collectionNameFinancialAccounts,
        );
        final creditsCol = _firebaseService.firestore.collection(
          collectionNameAccountBalanceCredits,
        );

        final accountRef = accountsCol.doc(accountId);
        final accountSnap = await transaction.get(accountRef);

        if (!accountSnap.exists) {
          throw const ValidationFailure('La cuenta no existe.');
        }
        final accountData = accountSnap.data()!;
        if (accountData['is_active'] != true) {
          throw const ValidationFailure('La cuenta no está activa.');
        }
        _assertAccountOwnedByUser(accountData, params.userId);

        final accountName = (accountData['name'] as String?)?.trim() ?? '';
        final accountType =
            (accountData['account_type'] as String?)?.trim() ?? 'cash';

        FinancialAccountTransactionHelpers.incrementAccountBalance(
          transaction,
          accountRef,
          params.amountCop,
        );

        final creditRef = creditsCol.doc();
        transaction.set(creditRef, {
          'user_id': params.userId,
          'account_id': accountId,
          'account_name': accountName,
          'account_type': accountType,
          'amount_cop': params.amountCop,
          'performed_by_name': performedBy,
          'note': noteTrimmed,
          'created_at': FieldValue.serverTimestamp(),
          ...firestoreShiftIdFields(params.shiftId),
        });
      });
    } on ValidationFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Consulta ingresos de saldo del usuario, ordenados por creación descendente.
  ///
  /// Retorna mapas con `id` inyectado para [AccountBalanceCreditRecord.fromMap].
  Future<List<Map<String, dynamic>>> getAccountBalanceCredits({
    required String userId,
    int limit = 100,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameAccountBalanceCredits)
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lee si el mes [calendarMonthKey] ya tiene retiro o decisión de reinversión.
  Future<OwnerProfitDispositionStatus> getOwnerProfitDispositionStatus({
    required String userId,
    required String calendarMonthKey,
  }) async {
    try {
      final docId = ownerProfitDispositionDocId(userId, calendarMonthKey);
      final fs = _firebaseService.firestore;
      final withdrawRef = fs
          .collection(collectionNameOwnerProfitWithdrawals)
          .doc(docId);
      final reinvestRef = fs
          .collection(collectionNameOwnerProfitReinvestDecisions)
          .doc(docId);
      final results = await Future.wait([
        withdrawRef.get(),
        reinvestRef.get(),
      ]);
      if (results[0].exists) return OwnerProfitDispositionStatus.withdrawn;
      if (results[1].exists) return OwnerProfitDispositionStatus.reinvested;
      return OwnerProfitDispositionStatus.pending;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Registra retiro (débito en cuenta) con id `{userId}_{calendarMonthKey}`.
  ///
  /// Rechaza si ya existe retiro o reinversión para ese mes.
  Future<void> recordOwnerProfitWithdrawal(
    RecordOwnerProfitWithdrawalParams params,
  ) async {
    final accountId = params.accountId.trim();
    if (accountId.isEmpty) {
      throw const ValidationFailure('Selecciona una cuenta.');
    }
    if (params.amountCop <= 0) {
      throw const ValidationFailure('El monto debe ser mayor que cero.');
    }
    final performedBy = params.performedByName.trim();
    if (performedBy.isEmpty) {
      throw const ValidationFailure(
        'Indica el nombre de quien registra el retiro.',
      );
    }
    if (performedBy.length > kBalanceTransferPerformedByNameMaxLength) {
      throw ValidationFailure(
        'El nombre no puede superar $kBalanceTransferPerformedByNameMaxLength caracteres.',
      );
    }
    final noteTrimmed = params.note?.trim();
    if (noteTrimmed != null &&
        noteTrimmed.length > kAccountBalanceCreditNoteMaxLength) {
      throw ValidationFailure(
        'La nota no puede superar $kAccountBalanceCreditNoteMaxLength caracteres.',
      );
    }

    try {
      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final docId = ownerProfitDispositionDocId(
          params.userId,
          params.calendarMonthKey,
        );
        final withdrawRef = fs
            .collection(collectionNameOwnerProfitWithdrawals)
            .doc(docId);
        final reinvestRef = fs
            .collection(collectionNameOwnerProfitReinvestDecisions)
            .doc(docId);

        final withdrawSnap = await transaction.get(withdrawRef);
        if (withdrawSnap.exists) {
          throw const ValidationFailure(
            'Ya registraste un retiro para este mes.',
          );
        }
        final reinvestSnap = await transaction.get(reinvestRef);
        if (reinvestSnap.exists) {
          throw const ValidationFailure(
            'Ya registraste reinversión para este mes. No puedes recaudar.',
          );
        }

        final account =
            await FinancialAccountTransactionHelpers.assertFinancialAccountForDebitWithSufficientBalance(
              transaction: transaction,
              fs: fs,
              accountId: accountId,
              userId: params.userId,
              amountCop: params.amountCop,
              insufficientBalanceMessage:
                  'Saldo insuficiente en la cuenta para este retiro.',
            );

        FinancialAccountTransactionHelpers.decrementAccountBalance(
          transaction,
          account.ref,
          params.amountCop,
        );

        final payload = <String, dynamic>{
          'user_id': params.userId,
          'calendar_month_key': params.calendarMonthKey,
          'amount_cop': params.amountCop,
          'suggested_amount_cop': params.suggestedAmountCop,
          'financial_account_id': accountId,
          'financial_account_name': account.name,
          'performed_by_name': performedBy,
          'created_at': FieldValue.serverTimestamp(),
        };
        if (noteTrimmed != null && noteTrimmed.isNotEmpty) {
          payload['note'] = noteTrimmed;
        }
        payload.addAll(firestoreShiftIdFields(params.shiftId));
        transaction.set(withdrawRef, payload);
      });
    } on ValidationFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Registra decisión de reinversión (sin movimiento de caja) para el mes.
  Future<void> recordOwnerProfitReinvestDecision(
    RecordOwnerProfitReinvestParams params,
  ) async {
    final performedBy = params.performedByName.trim();
    if (performedBy.isEmpty) {
      throw const ValidationFailure(
        'Indica el nombre de quien registra la decisión.',
      );
    }
    if (performedBy.length > kBalanceTransferPerformedByNameMaxLength) {
      throw ValidationFailure(
        'El nombre no puede superar $kBalanceTransferPerformedByNameMaxLength caracteres.',
      );
    }
    final noteTrimmed = params.note?.trim();
    if (noteTrimmed != null &&
        noteTrimmed.length > kAccountBalanceCreditNoteMaxLength) {
      throw ValidationFailure(
        'La nota no puede superar $kAccountBalanceCreditNoteMaxLength caracteres.',
      );
    }

    try {
      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final docId = ownerProfitDispositionDocId(
          params.userId,
          params.calendarMonthKey,
        );
        final withdrawRef = fs
            .collection(collectionNameOwnerProfitWithdrawals)
            .doc(docId);
        final reinvestRef = fs
            .collection(collectionNameOwnerProfitReinvestDecisions)
            .doc(docId);

        final withdrawSnap = await transaction.get(withdrawRef);
        if (withdrawSnap.exists) {
          throw const ValidationFailure(
            'Ya registraste un retiro para este mes. No puedes reinvertir.',
          );
        }
        final reinvestSnap = await transaction.get(reinvestRef);
        if (reinvestSnap.exists) {
          throw const ValidationFailure(
            'Ya registraste reinversión para este mes.',
          );
        }

        final payload = <String, dynamic>{
          'user_id': params.userId,
          'calendar_month_key': params.calendarMonthKey,
          'suggested_amount_cop': params.suggestedAmountCop,
          'performed_by_name': performedBy,
          'created_at': FieldValue.serverTimestamp(),
        };
        if (noteTrimmed != null && noteTrimmed.isNotEmpty) {
          payload['note'] = noteTrimmed;
        }
        transaction.set(reinvestRef, payload);
      });
    } on ValidationFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Historial de retiros del usuario, `created_at` descendente.
  Future<List<Map<String, dynamic>>> getOwnerProfitWithdrawals({
    required String userId,
    int limit = 100,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameOwnerProfitWithdrawals)
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Historial de decisiones de reinversión, `created_at` descendente.
  Future<List<Map<String, dynamic>>> getOwnerProfitReinvestDecisions({
    required String userId,
    int limit = 100,
  }) async {
    try {
      final snapshot = await _firebaseService.firestore
          .collection(collectionNameOwnerProfitReinvestDecisions)
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
