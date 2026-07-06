import 'package:flutter_test/flutter_test.dart';
import 'package:punto_frio_donde_angel/core/utils/financial/cash_close_reminder_utils.dart';
import 'package:punto_frio_donde_angel/data/models/auth/user_profile_model.dart';
import 'package:punto_frio_donde_angel/core/auth/app_role.dart';

void main() {
  group('shouldShowCashCloseReminderBanner', () {
    test('muestra banner si turno vencido aunque recordatorio desactivado', () {
      expect(
        shouldShowCashCloseReminderBanner(
          hasOpenShift: true,
          isShiftOverdue: true,
          reminderEnabled: false,
          reminderHour: 22,
          reminderMinute: 0,
          now: DateTime(2026, 6, 15, 10),
        ),
        isTrue,
      );
    });

    test('no muestra si no hay turno abierto', () {
      expect(
        shouldShowCashCloseReminderBanner(
          hasOpenShift: false,
          isShiftOverdue: false,
          reminderEnabled: true,
          reminderHour: 22,
          reminderMinute: 0,
          now: DateTime(2026, 6, 15, 23),
        ),
        isFalse,
      );
    });

    test('muestra después de la hora configurada', () {
      expect(
        shouldShowCashCloseReminderBanner(
          hasOpenShift: true,
          isShiftOverdue: false,
          reminderEnabled: true,
          reminderHour: 22,
          reminderMinute: 0,
          now: DateTime(2026, 6, 15, 22, 30),
        ),
        isTrue,
      );
    });

    test('no muestra antes de la hora configurada', () {
      expect(
        shouldShowCashCloseReminderBanner(
          hasOpenShift: true,
          isShiftOverdue: false,
          reminderEnabled: true,
          reminderHour: 22,
          reminderMinute: 0,
          now: DateTime(2026, 6, 15, 21, 59),
        ),
        isFalse,
      );
    });
  });

  group('normalizeCashCloseReminderTime', () {
    test('corrige medianoche legacy a 23:59', () {
      expect(
        normalizeCashCloseReminderTime(hour: 0, minute: 0),
        (23, 59),
      );
    });

    test('conserva otras horas de la madrugada', () {
      expect(
        normalizeCashCloseReminderTime(hour: 0, minute: 30),
        (0, 30),
      );
    });
  });

  group('isCashCloseReminderMidnight', () {
    test('detecta solo 00:00', () {
      expect(isCashCloseReminderMidnight(hour: 0, minute: 0), isTrue);
      expect(isCashCloseReminderMidnight(hour: 0, minute: 1), isFalse);
      expect(isCashCloseReminderMidnight(hour: 23, minute: 59), isFalse);
    });
  });

  group('UserProfileModel cash close reminder', () {
    test('usa defaults cuando faltan campos', () {
      final profile = UserProfileModel.fromFirestore(
        uid: 'u1',
        data: {
          'email': 'a@b.com',
          'name': 'Dueño',
          'role': 'owner',
        },
      );
      expect(profile.cashCloseReminderEnabled, isTrue);
      expect(profile.cashCloseReminderHour, 22);
      expect(profile.cashCloseReminderMinute, 0);
    });

    test('lee campos personalizados', () {
      final profile = UserProfileModel.fromFirestore(
        uid: 'u1',
        data: {
          'email': 'a@b.com',
          'name': 'Dueño',
          'role': 'owner',
          'cash_close_reminder_enabled': false,
          'cash_close_reminder_hour': 21,
          'cash_close_reminder_minute': 30,
        },
      );
      expect(profile.cashCloseReminderEnabled, isFalse);
      expect(profile.cashCloseReminderHour, 21);
      expect(profile.cashCloseReminderMinute, 30);
      expect(profile.role, AppRole.owner);
    });
  });
}
