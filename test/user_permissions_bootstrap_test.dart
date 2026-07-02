import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/auth/app_permission.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/data/services/auth/user_firestore_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart';
import 'package:punto_frio_donde_angel/data/services/general/firebase_service.dart'
    as names;

void main() {
  group('AppPermission bootstrap helpers', () {
    test('storedNeedsBootstrap is true for empty or incomplete maps', () {
      expect(AppPermission.storedNeedsBootstrap(const {}), isTrue);
      expect(
        AppPermission.storedNeedsBootstrap(const {'view_inventory': true}),
        isTrue,
      );
      expect(
        AppPermission.storedNeedsBootstrap(
          AppPermission.toFirestoreMap(AppPermission.defaultAssistantPermissions()),
        ),
        isFalse,
      );
    });

    test('bootstrapFirestoreMap uses legacy defaults when empty', () {
      final map = AppPermission.bootstrapFirestoreMap(const {});
      expect(
        map,
        AppPermission.toFirestoreMap(AppPermission.defaultAssistantPermissions()),
      );
    });

    test('bootstrapFirestoreMapForRole owner writes all true', () {
      final map = AppPermission.bootstrapFirestoreMapForRole(
        role: AppRole.owner,
        stored: const {},
      );
      expect(map, AppPermission.ownerFirestoreMap());
      expect(map.values.every((v) => v), isTrue);
    });
  });

  group('UserFirestoreService permissions bootstrap', () {
    const ownerId = 'owner_1';
    const assistantId = 'assistant_1';

    Future<UserFirestoreService> createService(FakeFirebaseFirestore fake) async {
      return UserFirestoreService(
        firebaseService: FirebaseService(firestore: fake),
      );
    }

    test('ensureUserPermissionsIfMissing writes all true for legacy owner',
        () async {
      final fake = FakeFirebaseFirestore();
      await fake.collection(names.collectionNameUsers).doc(ownerId).set({
        'email': 'o@test.com',
        'name': 'Dueño',
        'role': AppRoleFirestore.owner,
      });

      final svc = await createService(fake);
      final updated = await svc.ensureUserPermissionsIfMissing(ownerId);

      expect(updated.effectivePermissions, AppPermission.fullPermissions());
      final snap = await fake.collection(names.collectionNameUsers).doc(ownerId).get();
      final permissions = snap.data()!['permissions'] as Map;
      expect(permissions.length, AppPermission.values.length);
      expect(permissions.values.every((v) => v == true), isTrue);
    });

    test('ensureUserPermissionsIfMissing writes defaults for legacy assistant',
        () async {
      final fake = FakeFirebaseFirestore();
      await fake.collection(names.collectionNameUsers).doc(assistantId).set({
        'email': 'a@test.com',
        'name': 'Ayudante',
        'role': AppRoleFirestore.assistant,
        'owner_user_id': ownerId,
      });

      final svc = await createService(fake);
      final updated = await svc.ensureUserPermissionsIfMissing(assistantId);

      expect(
        updated.effectivePermissions,
        AppPermission.defaultAssistantPermissions(),
      );
      final snap =
          await fake.collection(names.collectionNameUsers).doc(assistantId).get();
      final permissions = snap.data()!['permissions'] as Map;
      expect(permissions['view_inventory'], isTrue);
      expect(permissions['access_daily_lending'], isFalse);
    });

    test('ensureUserPermissionsIfMissing does not overwrite custom assistant map',
        () async {
      final fake = FakeFirebaseFirestore();
      final custom = AppPermission.toFirestoreMap(const {
        AppPermission.accessDailyLending,
      });
      await fake.collection(names.collectionNameUsers).doc(assistantId).set({
        'email': 'a@test.com',
        'name': 'Ayudante',
        'role': AppRoleFirestore.assistant,
        'owner_user_id': ownerId,
        'permissions': custom,
      });

      final svc = await createService(fake);
      final updated = await svc.ensureUserPermissionsIfMissing(assistantId);

      expect(updated.permissions['access_daily_lending'], isTrue);
      expect(updated.permissions['view_inventory'], isFalse);
    });

    test('backfillAssistantsPermissionsForOwner updates team assistants', () async {
      final fake = FakeFirebaseFirestore();
      await fake.collection(names.collectionNameUsers).doc(assistantId).set({
        'email': 'a@test.com',
        'name': 'Ayudante',
        'role': AppRoleFirestore.assistant,
        'owner_user_id': ownerId,
      });

      final svc = await createService(fake);
      final count = await svc.backfillAssistantsPermissionsForOwner(ownerId);

      expect(count, 1);
      final snap =
          await fake.collection(names.collectionNameUsers).doc(assistantId).get();
      expect(snap.data()!['permissions'], isNotNull);
    });
  });
}
