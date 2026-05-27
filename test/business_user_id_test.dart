import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/errors/app_failure.dart';
import 'package:punto_frio_donde_angel/data/models/auth/user_profile_model.dart';

void main() {
  group('UserProfileModel.businessUserId', () {
    test('owner uses own uid as tenant', () {
      const profile = UserProfileModel(
        uid: 'owner-1',
        email: 'o@test.com',
        name: 'Dueño',
        role: AppRole.owner,
      );
      expect(profile.businessUserId, 'owner-1');
      expect(() => profile.validateBusinessContext(), returnsNormally);
    });

    test('assistant uses owner_user_id as tenant', () {
      const profile = UserProfileModel(
        uid: 'asst-1',
        email: 'a@test.com',
        name: 'Ayudante',
        role: AppRole.assistant,
        ownerUserId: 'owner-1',
      );
      expect(profile.businessUserId, 'owner-1');
      expect(() => profile.validateBusinessContext(), returnsNormally);
    });

    test('assistant without owner_user_id fails validation', () {
      const profile = UserProfileModel(
        uid: 'asst-1',
        email: 'a@test.com',
        name: 'Ayudante',
        role: AppRole.assistant,
      );
      expect(profile.businessUserId, isEmpty);
      expect(
        () => profile.validateBusinessContext(),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('UserProfileModel.fromFirestore', () {
    test('parses owner_user_id for assistant', () {
      final profile = UserProfileModel.fromFirestore(
        uid: 'asst-1',
        data: {
          'email': 'a@test.com',
          'name': 'Ayudante',
          'role': 'assistant',
          'owner_user_id': 'owner-99',
        },
      );
      expect(profile.ownerUserId, 'owner-99');
      expect(profile.businessUserId, 'owner-99');
    });
  });
}
