import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/services/stock_movement_service.dart';
import 'package:punto_frio_donde_angel/data/models/models.dart';
import 'package:punto_frio_donde_angel/data/services/debt/debt_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_debtor_update';

  test('updateDebtor sincroniza nombre en debtors y cabeceras debts', () async {
    final fake = FakeFirebaseFirestore();
    final svc = DebtFirestoreService(
      firebaseService: FirebaseService(firestore: fake),
      stockMovementService: StockMovementService(),
    );

    final debtorId = await svc.createDebtor(
      userId: userId,
      name: 'Ana López',
      phone: '3001112233',
    );

    await fake.collection(names.collectionNameDebts).doc('debt1').set({
      'id': 'debt1',
      'user_id': userId,
      'debtor_id': debtorId,
      'debtor_name': 'Ana López',
      'status': DebtStatus.open.value,
      'total_amount_cop': 10000,
      'paid_amount_cop': 0,
      'remaining_amount_cop': 10000,
      'created_at': DateTime(2026, 1, 1),
      'lines_count': 0,
    });

    await svc.updateDebtor(
      userId: userId,
      params: UpdateDebtorParams(
        debtorId: debtorId,
        name: 'Ana García',
        phone: '3009998877',
      ),
    );

    final debtorSnap =
        await fake.collection(names.collectionNameDebtors).doc(debtorId).get();
    expect(debtorSnap.data()!['name'], 'Ana García');
    expect(debtorSnap.data()!['phone'], '3009998877');

    final debtSnap =
        await fake.collection(names.collectionNameDebts).doc('debt1').get();
    expect(debtSnap.data()!['debtor_name'], 'Ana García');
  });
}
