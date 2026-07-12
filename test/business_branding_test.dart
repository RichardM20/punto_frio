import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/constants/business_branding_constants.dart';
import 'package:punto_frio_donde_angel/core/services/business_branding_service.dart';
import 'package:punto_frio_donde_angel/data/models/auth/user_profile_model.dart';

void main() {
  group('UserProfileModel business_display_name', () {
    test('fromFirestore reads business_display_name when present', () {
      final profile = UserProfileModel.fromFirestore(
        uid: 'owner1',
        data: const {
          'email': 'owner@test.com',
          'name': 'Juan',
          'role': 'owner',
          'business_display_name': '  Mi Bodega  ',
        },
      );

      expect(profile.businessDisplayName, 'Mi Bodega');
    });

    test('fromFirestore defaults business_display_name to empty', () {
      final profile = UserProfileModel.fromFirestore(
        uid: 'owner1',
        data: const {
          'email': 'owner@test.com',
          'name': 'Juan',
          'role': 'owner',
        },
      );

      expect(profile.businessDisplayName, '');
    });
  });

  group('BusinessBrandingService displayName', () {
    test('uses default when stored name is empty', () {
      final service = BusinessBrandingService.instance;
      service.clear();

      expect(service.displayName, kDefaultBusinessDisplayName);
      expect(service.storedBusinessDisplayName, '');
    });

    test('uses stored name when set', () {
      final service = BusinessBrandingService.instance;
      service.displayNameRx.value = 'Punto Frío Angel';

      expect(service.displayName, 'Punto Frío Angel');
      expect(service.storedBusinessDisplayName, 'Punto Frío Angel');

      service.clear();
    });
  });
}
