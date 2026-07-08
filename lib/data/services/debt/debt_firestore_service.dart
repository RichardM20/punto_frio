import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Persistencia de deudores y deudas (fiados) en Firestore.
class DebtFirestoreService {
  /// Inyecta Firestore y reglas de stock compartidas con ventas.
  DebtFirestoreService({
    required FirebaseService firebaseService,
    required StockMovementService stockMovementService,
  }) : _firebaseService = firebaseService,
       _stockMovementService = stockMovementService;

  final FirebaseService _firebaseService;
  final StockMovementService _stockMovementService;

  /// Crea un deudor y retorna el id del documento.
  Future<String> createDebtor({
    required String userId,
    required String name,
    String phone = '',
  }) async {
    try {
      final ref = _firebaseService.firestore
          .collection(collectionNameDebtors)
          .doc();
      await ref.set({
        'id': ref.id,
        'user_id': userId,
        'name': name.trim(),
        'phone': phone.trim(),
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
      return ref.id;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Stream reactivo de deudores del [userId].
  Stream<List<Map<String, dynamic>>> watchDebtors(String userId) {
    return _firebaseService.firestore
        .collection(collectionNameDebtors)
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return <String, dynamic>{...data, 'id': doc.id};
          }).toList(),
        );
  }

  /// Deudas del usuario (todas); la UI puede filtrar por [DebtStatus].
  Stream<List<Map<String, dynamic>>> watchDebts(String userId) {
    return _firebaseService.firestore
        .collection(collectionNameDebts)
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return <String, dynamic>{...data, 'id': doc.id};
          }).toList(),
        );
  }

  /// Lee un deudor por id; null si no existe o [userId] no coincide.
  Future<Map<String, dynamic>?> getDebtorMap({
    required String userId,
    required String debtorId,
  }) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameDebtors)
          .doc(debtorId)
          .get();
      if (!snap.exists) return null;
      final data = snap.data()!;
      if ((data['user_id'] as String?) != userId) return null;
      return <String, dynamic>{...data, 'id': snap.id};
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Actualiza nombre y teléfono del deudor y sincroniza [debtor_name] en sus fiados.
  ///
  /// Si el nombre cambia, actualiza todas las cabeceras `debts` con el mismo
  /// [debtor_id] del tenant (abiertos y pagados) para que listados y detalle coincidan.
  Future<void> updateDebtor({
    required String userId,
    required UpdateDebtorParams params,
  }) async {
    try {
      final trimmedName = params.name.trim();
      if (trimmedName.isEmpty) {
        throw const ValidationFailure('El nombre del deudor es obligatorio.');
      }
      final trimmedPhone = params.phone.trim();
      final debtorRef = _firebaseService.firestore
          .collection(collectionNameDebtors)
          .doc(params.debtorId);
      final debtorSnap = await debtorRef.get();
      if (!debtorSnap.exists) {
        throw const ValidationFailure('No se encontró el deudor.');
      }
      final debtorData = debtorSnap.data()!;
      if ((debtorData['user_id'] as String?) != userId) {
        throw const ValidationFailure('No se encontró el deudor.');
      }
      final previousName = (debtorData['name'] as String?)?.trim() ?? '';
      final nameChanged = previousName != trimmedName;

      final batch = _firebaseService.firestore.batch();
      batch.update(debtorRef, {
        'name': trimmedName,
        'phone': trimmedPhone,
        'updated_at': FieldValue.serverTimestamp(),
      });

      if (nameChanged) {
        final debtsSnap = await _firebaseService.firestore
            .collection(collectionNameDebts)
            .where('user_id', isEqualTo: userId)
            .where('debtor_id', isEqualTo: params.debtorId)
            .get();
        for (final doc in debtsSnap.docs) {
          batch.update(doc.reference, {'debtor_name': trimmedName});
        }
      }

      await batch.commit();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Fiados abiertos de un deudor (lectura puntual para export PDF).
  Future<List<Map<String, dynamic>>> getOpenDebtMapsForDebtor({
    required String userId,
    required String debtorId,
  }) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameDebts)
          .where('user_id', isEqualTo: userId)
          .where('debtor_id', isEqualTo: debtorId)
          .where('status', isEqualTo: DebtStatus.open.value)
          .get();
      final list = snap.docs
          .map((doc) => <String, dynamic>{...doc.data(), 'id': doc.id})
          .toList();
      list.sort((a, b) {
        final ta = dateTimeFromFirestoreField(a['created_at']);
        final tb = dateTimeFromFirestoreField(b['created_at']);
        if (ta == null && tb == null) return 0;
        if (ta == null) return 1;
        if (tb == null) return -1;
        return tb.compareTo(ta);
      });
      return list;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Crea deuda con líneas, descuenta [stockUnits] en la misma transacción.
  Future<String> createDebt(
    CreateDebtParams params, {
    required String userId,
    required String userName,
  }) async {
    try {
      if (params.lines.isEmpty) {
        throw const ValidationFailure('Agrega al menos un producto a la cuenta por cobrar.');
      }
      for (final line in params.lines) {
        if (line.quantity <= 0) {
          throw const ValidationFailure('La cantidad debe ser mayor que cero.');
        }
        if (line.unitPriceCop <= 0) {
          throw const ValidationFailure(
            'El precio pactado debe ser mayor que cero.',
          );
        }
      }

      final cartItems = params.lines
          .map((e) => e.toCartItemForStockValidation())
          .toList();
      _stockMovementService.validateItems(cartItems);
      final unitsByProduct = _stockMovementService.aggregateUnitsByProduct(
        cartItems,
      );
      final totalAmount = params.lines.fold<int>(
        0,
        (a, b) => a + b.lineTotalCop,
      );
      final totalCostCop = totalDebtCostCopFromLines(params.lines);

      return await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;

        final currentStockByProduct = <String, int>{};
        for (final productId in unitsByProduct.keys) {
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(productId);
          final snap = await transaction.get(productRef);
          if (!snap.exists) {
            throw ValidationFailure('Producto no encontrado: $productId');
          }
          final pdata = snap.data()!;
          currentStockByProduct[productId] =
              (pdata['stockUnits'] as num?)?.toInt() ?? 0;
        }
        _stockMovementService.ensureEnoughStock(
          currentStockByProduct: currentStockByProduct,
          requiredUnitsByProduct: unitsByProduct,
        );

        final debtRef = fs.collection(collectionNameDebts).doc();
        final lineIds = <String>[];

        for (var i = 0; i < params.lines.length; i++) {
          final line = params.lines[i];
          final lineRef = debtRef.collection(collectionNameDebtLines).doc();
          lineIds.add(lineRef.id);
          transaction.set(
            lineRef,
            createDebtLineFirestorePayload(
              lineId: lineRef.id,
              line: line,
              sortOrder: i,
            ),
          );

          final productRef = fs
              .collection(collectionNameProduct)
              .doc(line.product.id);
          transaction.update(productRef, {
            'stockUnits': FieldValue.increment(-line.unitsToDeduct),
          });
        }

        transaction.set(debtRef, {
          'id': debtRef.id,
          'user_id': userId,
          'user_name': userName,
          'debtor_id': params.debtorId,
          'debtor_name': params.debtorName.trim(),
          'status': DebtStatus.open.value,
          'total_amount_cop': totalAmount,
          'paid_amount_cop': 0,
          'remaining_amount_cop': totalAmount,
          'total_cost_cop': totalCostCop,
          'created_at': FieldValue.serverTimestamp(),
          'closed_at': null,
          'sale_id': null,
          'line_document_ids': lineIds,
          'payment_document_ids': <String>[],
          'lines_count': params.lines.length,
        });

        return debtRef.id;
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Añade líneas a una deuda **abierta**: valida usuario, estado, stock y decrementa inventario en la misma transacción.
  ///
  /// Incrementa `total_amount_cop` y `remaining_amount_cop` en la suma de los nuevos subtotales; no modifica `paid_amount_cop`.
  /// Las nuevas subcolección `lines` usan `sort_order` continuando tras `lines_count` actual del documento de cabecera.
  Future<void> appendLinesToOpenDebt({
    required String userId,
    required String debtId,
    required List<CreateDebtLineInput> lines,
  }) async {
    try {
      final trimmedDebtId = debtId.trim();
      if (trimmedDebtId.isEmpty) {
        throw const ValidationFailure('Identificador de deuda inválido.');
      }
      if (lines.isEmpty) {
        throw const ValidationFailure('Agrega al menos un producto.');
      }
      for (final line in lines) {
        if (line.quantity <= 0) {
          throw const ValidationFailure('La cantidad debe ser mayor que cero.');
        }
        if (line.unitPriceCop <= 0) {
          throw const ValidationFailure(
            'El precio pactado debe ser mayor que cero.',
          );
        }
      }

      final cartItems = lines
          .map((e) => e.toCartItemForStockValidation())
          .toList();
      _stockMovementService.validateItems(cartItems);
      final unitsByProduct = _stockMovementService.aggregateUnitsByProduct(
        cartItems,
      );
      final deltaTotal = lines.fold<int>(0, (a, b) => a + b.lineTotalCop);
      final deltaCostCop = totalDebtCostCopFromLines(lines);

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;

        final debtRef = fs.collection(collectionNameDebts).doc(trimmedDebtId);
        final debtSnap = await transaction.get(debtRef);
        if (!debtSnap.exists || debtSnap.data() == null) {
          throw const ValidationFailure('La deuda no existe.');
        }
        final debtData = debtSnap.data()!;
        final owner = ((debtData['user_id'] as String?) ?? '').trim();
        if (owner != userId.trim()) {
          throw const ValidationFailure(
            'No tienes permiso para modificar esta deuda.',
          );
        }
        final status = DebtStatus.fromString(debtData['status'] as String?);
        if (status != DebtStatus.open) {
          throw const ValidationFailure(
            'Solo se pueden sumar productos a deudas abiertas.',
          );
        }

        final currentStockByProduct = <String, int>{};
        for (final productId in unitsByProduct.keys) {
          final productRef = fs
              .collection(collectionNameProduct)
              .doc(productId);
          final snap = await transaction.get(productRef);
          if (!snap.exists) {
            throw ValidationFailure('Producto no encontrado: $productId');
          }
          final pdata = snap.data()!;
          currentStockByProduct[productId] =
              (pdata['stockUnits'] as num?)?.toInt() ?? 0;
        }
        _stockMovementService.ensureEnoughStock(
          currentStockByProduct: currentStockByProduct,
          requiredUnitsByProduct: unitsByProduct,
        );

        final prevCount =
            (debtData['lines_count'] as num?)?.toInt() ??
            ((debtData['line_document_ids'] as List?)?.length ?? 0);

        final newIds = <String>[];
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          final lineRef = debtRef.collection(collectionNameDebtLines).doc();
          newIds.add(lineRef.id);
          transaction.set(
            lineRef,
            createDebtLineFirestorePayload(
              lineId: lineRef.id,
              line: line,
              sortOrder: prevCount + i,
            ),
          );

          final productRef = fs
              .collection(collectionNameProduct)
              .doc(line.product.id);
          transaction.update(productRef, {
            'stockUnits': FieldValue.increment(-line.unitsToDeduct),
          });
        }

        transaction.update(debtRef, {
          'total_amount_cop': FieldValue.increment(deltaTotal),
          'remaining_amount_cop': FieldValue.increment(deltaTotal),
          'total_cost_cop': FieldValue.increment(deltaCostCop),
          'lines_count': prevCount + lines.length,
          'line_document_ids': FieldValue.arrayUnion(newIds),
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Registra un abono en una sola transacción Firestore.
  ///
  /// Siempre: valida deuda abierta y monto, escribe el doc en `payments`, acredita la
  /// cuenta del tramo con [FinancialAccountTransactionHelpers.incrementAccountBalance].
  ///
  /// Si el abono deja saldo **> 0**: solo actualiza totales en la cabecera de la deuda.
  ///
  /// Si el abono **liquida** (`remaining == 0`): antes de escribir, lee en la misma
  /// transacción todos los abonos previos y las líneas (requisito de Firestore: lecturas
  /// antes de escrituras); construye [SaveSaleParams] y llama a
  /// [SaleFirestoreTransactionWrites.writeSaleDocumentsInTransaction] con
  /// `deductStockFromProducts: false` (el stock ya salió al crear el fiado; el dinero
  /// ya entró por abonos). La venta ledger usa `saleRecordedAt` = `created_at` de la
  /// deuda para que el histórico de ventas refleje la fecha del fiado. Consolida
  /// tramos con [consolidateSplitsForSaleLedger].
  Future<void> registerDebtPayment({
    required String userId,
    required RegisterDebtPaymentParams params,
  }) async {
    try {
      if (params.amountCop <= 0) {
        throw const ValidationFailure(
          'El monto del abono debe ser mayor que cero.',
        );
      }

      await _firebaseService.runTransaction((transaction) async {
        final fs = _firebaseService.firestore;
        final debtRef = fs
            .collection(collectionNameDebts)
            .doc(params.debtId.trim());
        final debtSnap = await transaction.get(debtRef);
        if (!debtSnap.exists) {
          throw const ValidationFailure('La deuda no existe.');
        }
        final debtData = debtSnap.data()!;
        final status = DebtStatus.fromString(debtData['status'] as String?);
        if (status != DebtStatus.open) {
          throw const ValidationFailure('Esta deuda ya está cerrada.');
        }

        final remaining =
            (debtData['remaining_amount_cop'] as num?)?.toInt() ?? 0;
        if (params.amountCop > remaining) {
          throw const ValidationFailure(
            'El abono supera el saldo pendiente de la deuda.',
          );
        }

        final paidBefore = (debtData['paid_amount_cop'] as num?)?.toInt() ?? 0;
        final total = (debtData['total_amount_cop'] as num?)?.toInt() ?? 0;
        final newPaid = paidBefore + params.amountCop;
        final newRemaining = total - newPaid;

        final paymentSplit = params.split;
        final accountRef =
            await FinancialAccountTransactionHelpers.assertAccountReadableForSaleCredit(
              transaction: transaction,
              fs: fs,
              split: paymentSplit,
              userId: userId,
            );

        final existingPaymentIds =
            (debtData['payment_document_ids'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            <String>[];

        final lineIds =
            (debtData['line_document_ids'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            <String>[];

        // Firestore: todas las lecturas de la transacción antes de las escrituras.
        final priorPaymentSnaps = <DocumentSnapshot<Map<String, dynamic>>>[];
        final lineSnaps = <DocumentSnapshot<Map<String, dynamic>>>[];
        if (newRemaining == 0) {
          for (final pid in existingPaymentIds) {
            final pRef = debtRef
                .collection(collectionNameDebtPayments)
                .doc(pid);
            priorPaymentSnaps.add(await transaction.get(pRef));
          }
          for (final lineId in lineIds) {
            final lineRef = debtRef
                .collection(collectionNameDebtLines)
                .doc(lineId);
            lineSnaps.add(await transaction.get(lineRef));
          }
        }

        final paymentRef = debtRef.collection(collectionNameDebtPayments).doc();
        transaction.set(paymentRef, {
          'id': paymentRef.id,
          'amount_cop': params.amountCop,
          'payment_method': paymentSplit.paymentMethod,
          'payment_method_label': paymentSplit.paymentMethodLabel,
          'financial_account_id': paymentSplit.financialAccountId,
          'financial_account_name': paymentSplit.financialAccountName,
          // Mismo valor que `payment_method` (cash|bank); nombre legacy en esquema.
          'financial_account_type': paymentSplit.paymentMethod,
          'created_at': FieldValue.serverTimestamp(),
          ...firestoreShiftIdFields(params.shiftId),
        });

        FinancialAccountTransactionHelpers.incrementAccountBalance(
          transaction,
          accountRef,
          params.amountCop,
        );

        if (newRemaining > 0) {
          transaction.update(debtRef, {
            'paid_amount_cop': newPaid,
            'remaining_amount_cop': newRemaining,
            'payment_document_ids': FieldValue.arrayUnion([paymentRef.id]),
            'updated_at': FieldValue.serverTimestamp(),
          });
          return;
        }

        // --- Liquidación: venta solo registro (sin stock ni nueva acreditación total). ---
        if (lineIds.isEmpty) {
          throw const ValidationFailure(
            'La deuda no tiene líneas registradas.',
          );
        }

        // Incluye el abono actual + histórico; luego ≤2 tramos para validateForSale.
        final paymentSplitsForLedger = <PaymentSplit>[paymentSplit];
        for (final pSnap in priorPaymentSnaps) {
          if (pSnap.exists && pSnap.data() != null) {
            paymentSplitsForLedger.add(
              DebtPaymentModel.fromMap(pSnap.data()!).toPaymentSplit(),
            );
          }
        }

        final consolidated = consolidateSplitsForSaleLedger(
          paymentSplitsForLedger,
        );
        validateConsolidatedLedgerSaleSplits(consolidated);

        final userName = (debtData['user_name'] as String?) ?? '';

        // [CartItemModel] para el writer de venta: un solo precio por línea (histórico fiado).
        final saleItems = <CartItemModel>[];
        for (final lineSnap in lineSnaps) {
          if (!lineSnap.exists || lineSnap.data() == null) continue;
          final lm = DebtLineModel.fromMap(lineSnap.data()!);
          saleItems.add(cartItemFromDebtLine(lm));
        }

        if (saleItems.isEmpty) {
          throw const ValidationFailure(
            'No se pudieron leer las líneas de la deuda.',
          );
        }

        final saleRef = fs.collection(collectionNameSales).doc();
        // La venta ledger queda con la misma fecha contable que el alta del fiado.
        final saleRecordedAt = dateTimeFromFirestoreField(
          debtData['created_at'],
        );
        final frozenCostCop = (debtData['total_cost_cop'] as num?)?.toInt() ?? 0;
        final saleParams = SaveSaleParams(
          items: saleItems,
          subtotalBeforeDiscount: total,
          discountAmount: 0,
          total: total,
          userId: userId,
          userName: userName,
          paymentSplits: consolidated,
          saleRecordedAt: saleRecordedAt,
          totalCostCop: frozenCostCop,
        );

        SaleFirestoreTransactionWrites.writeSaleDocumentsInTransaction(
          transaction: transaction,
          fs: fs,
          saleRef: saleRef,
          params: saleParams,
          deductStockFromProducts: false,
        );

        transaction.update(debtRef, {
          'paid_amount_cop': newPaid,
          'remaining_amount_cop': 0,
          'payment_document_ids': FieldValue.arrayUnion([paymentRef.id]),
          'status': DebtStatus.paid.value,
          'closed_at': FieldValue.serverTimestamp(),
          'sale_id': saleRef.id,
          'updated_at': FieldValue.serverTimestamp(),
        });
      });
    } on AppFailure {
      rethrow;
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Lee la cabecera de una deuda por id.
  Future<Map<String, dynamic>?> getDebtMap(String debtId) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameDebts)
          .doc(debtId)
          .get();
      if (!snap.exists) return null;
      return {...snap.data()!, 'id': snap.id};
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Líneas de una deuda (una lectura; no transaccional).
  Future<List<Map<String, dynamic>>> getDebtLines(String debtId) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameDebts)
          .doc(debtId)
          .collection(collectionNameDebtLines)
          .orderBy('sort_order')
          .get();
      return snap.docs
          .map(
            (d) => <String, dynamic>{...d.data(), 'id': d.data()['id'] ?? d.id},
          )
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }

  /// Abonos de una deuda ordenados por fecha descendente.
  Future<List<Map<String, dynamic>>> getDebtPayments(String debtId) async {
    try {
      final snap = await _firebaseService.firestore
          .collection(collectionNameDebts)
          .doc(debtId)
          .collection(collectionNameDebtPayments)
          .orderBy('created_at', descending: true)
          .get();
      return snap.docs
          .map(
            (d) => <String, dynamic>{...d.data(), 'id': d.data()['id'] ?? d.id},
          )
          .toList();
    } catch (e, stack) {
      throw FailureMapper.fromAny(e, stackTrace: stack);
    }
  }
}
