import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/auth/app_permission.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';

void main() {
  group('RoleCapabilities', () {
    test('owner has full management capabilities', () {
      const caps = RoleCapabilities(AppRole.owner);
      expect(caps.canCreateProducts, isTrue);
      expect(caps.canViewWeekSummary, isTrue);
      expect(caps.canManageFinancialAccounts, isTrue);
      expect(caps.canRegisterPurchases, isTrue);
      expect(caps.canCreateAssistants, isTrue);
      expect(caps.canAccessDailyLending, isTrue);
    });

    test('assistant is limited to operations', () {
      const caps = RoleCapabilities(AppRole.assistant);
      expect(caps.canCreateProducts, isFalse);
      expect(caps.canViewWeekSummary, isFalse);
      expect(caps.canManageFinancialAccounts, isFalse);
      expect(caps.canRegisterPurchases, isFalse);
      expect(caps.canCreateAssistants, isFalse);
      expect(caps.canOperateSalesAndDebts, isTrue);
      expect(caps.canViewInventory, isTrue);
      expect(caps.canAccessDailyLending, isFalse);
    });

    test('assistant with explicit permission', () {
      final caps = RoleCapabilities(
        AppRole.assistant,
        grantedPermissions: {
          AppPermission.accessDailyLending,
        },
      );
      expect(caps.canAccessDailyLending, isTrue);
      expect(caps.canCreateProducts, isFalse);
    });

    test('null role without session falls back to assistant capabilities', () {
      final caps = capabilitiesForRole(null);
      expect(caps.isAssistant, isTrue);
      expect(caps.canCreateProducts, isFalse);
    });
  });

  group('AppRoleFirestore', () {
    test('roundtrips owner and assistant', () {
      expect(
        AppRoleFirestore.fromFirestoreValue(AppRoleFirestore.owner),
        AppRole.owner,
      );
      expect(
        AppRoleFirestore.toFirestoreValue(AppRole.assistant),
        AppRoleFirestore.assistant,
      );
    });
  });
}
