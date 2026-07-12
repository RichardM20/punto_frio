import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/data/models/financial/account_type.dart';
import 'package:punto_frio_donde_angel/data/services/financial/financial_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  const userId = 'user_caja_mayor';

  Future<({FinancialFirestoreService service, FakeFirebaseFirestore firestore})>
  createContext() async {
    final fake = FakeFirebaseFirestore();
    final firebaseService = FirebaseService(firestore: fake);
    final service = FinancialFirestoreService(firebaseService: firebaseService);
    return (service: service, firestore: fake);
  }

  group('FinancialFirestoreService caja mayor (fake Firestore)', () {
    test(
      'createAccount con isCajaMayor persiste flag en cuenta efectivo',
      () async {
        final ctx = await createContext();
        await ctx.service.createAccount(
          userId: userId,
          name: 'Caja principal',
          accountType: AccountType.cash,
          isCajaMayor: true,
        );
        final docs = await ctx.firestore
            .collection(names.collectionNameFinancialAccounts)
            .get();
        expect(docs.docs, hasLength(1));
        expect(docs.docs.single.data()['is_caja_mayor'], isTrue);
      },
    );

    test('createAccount isCajaMayor desmarca la caja mayor anterior', () async {
      final ctx = await createContext();
      final coll = ctx.firestore.collection(
        names.collectionNameFinancialAccounts,
      );
      await coll.doc('acc_a').set({
        'user_id': userId,
        'name': 'Caja A',
        'account_type': 'cash',
        'current_balance': 0,
        'is_active': true,
        'is_caja_mayor': true,
      });
      await ctx.service.createAccount(
        userId: userId,
        name: 'Caja B',
        accountType: AccountType.cash,
        isCajaMayor: true,
      );
      final a = await coll.doc('acc_a').get();
      final b = (await coll.get()).docs.firstWhere((d) => d.id != 'acc_a');
      expect(a.data()!['is_caja_mayor'], isFalse);
      expect(b.data()['is_caja_mayor'], isTrue);
    });

    test('updateAccount activar caja mayor desmarca otra cuenta', () async {
      final ctx = await createContext();
      final coll = ctx.firestore.collection(
        names.collectionNameFinancialAccounts,
      );
      await coll.doc('acc_a').set({
        'user_id': userId,
        'name': 'Caja A',
        'account_type': 'cash',
        'current_balance': 0,
        'is_active': true,
        'is_caja_mayor': true,
      });
      await coll.doc('acc_b').set({
        'user_id': userId,
        'name': 'Caja B',
        'account_type': 'cash',
        'current_balance': 0,
        'is_active': true,
        'is_caja_mayor': false,
      });
      await ctx.service.updateAccount(
        userId: userId,
        accountId: 'acc_b',
        name: 'Caja B',
        isCajaMayor: true,
      );
      final a = await coll.doc('acc_a').get();
      final b = await coll.doc('acc_b').get();
      expect(a.data()!['is_caja_mayor'], isFalse);
      expect(b.data()!['is_caja_mayor'], isTrue);
    });

    test(
      'createAccount isCajaMayor en cuenta bank persiste flag',
      () async {
        final ctx = await createContext();
        await ctx.service.createAccount(
          userId: userId,
          name: 'Bancolombia',
          accountType: AccountType.bank,
          isCajaMayor: true,
        );
        final docs = await ctx.firestore
            .collection(names.collectionNameFinancialAccounts)
            .get();
        expect(docs.docs, hasLength(1));
        expect(docs.docs.single.data()['account_type'], 'bank');
        expect(docs.docs.single.data()['is_caja_mayor'], isTrue);
      },
    );

    test(
      'updateAccount isCajaMayor en cuenta bank activa flag y desmarca otra',
      () async {
        final ctx = await createContext();
        final coll = ctx.firestore.collection(
          names.collectionNameFinancialAccounts,
        );
        await coll.doc('acc_a').set({
          'user_id': userId,
          'name': 'Caja A',
          'account_type': 'cash',
          'current_balance': 0,
          'is_active': true,
          'is_caja_mayor': true,
        });
        await coll.doc('bank_1').set({
          'user_id': userId,
          'name': 'Banco',
          'account_type': 'bank',
          'current_balance': 0,
          'is_active': true,
          'is_caja_mayor': false,
        });
        await ctx.service.updateAccount(
          userId: userId,
          accountId: 'bank_1',
          name: 'Banco',
          isCajaMayor: true,
        );
        final a = await coll.doc('acc_a').get();
        final b = await coll.doc('bank_1').get();
        expect(a.data()!['is_caja_mayor'], isFalse);
        expect(b.data()!['is_caja_mayor'], isTrue);
      },
    );
  });
}
