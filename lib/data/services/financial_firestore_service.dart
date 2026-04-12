import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/core/errors/failure_mapper.dart';

import '../models/account_type.dart';
import 'firebase_service.dart';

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
    if (owner != null &&
        owner.isNotEmpty &&
        owner != userId) {
      throw const ValidationFailure(
        'Esta cuenta pertenece a otro usuario.',
      );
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
  /// Lanza [AppFailure] mapeado ante error de red o permisos.
  Future<void> createAccount({
    required String userId,
    required String name,
    required AccountType accountType,
    int initialBalance = 0,
  }) async {
    try {
      final ref = _firebaseService.firestore
          .collection(collectionNameFinancialAccounts)
          .doc();
      await ref.set({
        'user_id': userId,
        'name': name,
        'account_type': accountType.value,
        'current_balance': initialBalance,
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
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
}
