import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:punto_frio_donde_angel/core/routes/app_pages.dart';
import 'package:punto_frio_donde_angel/core/services/logger_service.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Programa notificación local diaria para recordar el cierre de caja (móvil nativo).
///
/// En web no programa push; el aviso se muestra con banner en inventario.
class CashCloseReminderService {
  CashCloseReminderService._();

  static final CashCloseReminderService instance = CashCloseReminderService._();

  static const _notificationId = 904221;
  static const _channelId = 'cash_close_reminder_channel';
  static const _payloadCashShift = 'cash_shift';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _pendingCashShiftNavigation = false;

  bool get pendingCashShiftNavigation => _pendingCashShiftNavigation;

  /// Inicializa el plugin y la zona horaria local.
  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;

    tz_data.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (e) {
      LoggerService.error(
        'CashCloseReminderService',
        'No se pudo resolver zona horaria; se usa local del dispositivo',
        e,
      );
      tz.setLocalLocation(tz.local);
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchDetails?.notificationResponse?.payload == _payloadCashShift) {
      _pendingCashShiftNavigation = true;
    }

    _initialized = true;
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (response.payload == _payloadCashShift) {
      _navigateToCashShift();
    }
  }

  void _navigateToCashShift() {
    if (Get.key.currentContext != null) {
      Get.toNamed(Routes.CASH_SHIFT);
      return;
    }
    _pendingCashShiftNavigation = true;
  }

  /// Navega a cierre de caja si el usuario abrió la app desde la notificación.
  void consumePendingNavigation() {
    if (!_pendingCashShiftNavigation) return;
    _pendingCashShiftNavigation = false;
    if (Get.key.currentContext != null) {
      Get.toNamed(Routes.CASH_SHIFT);
    }
  }

  /// Solicita permiso de notificaciones (Android 13+ / iOS).
  Future<bool> ensurePermission() async {
    if (kIsWeb) return false;
    final status = await Permission.notification.status;
    if (status.isGranted) return true;
    final result = await Permission.notification.request();
    return result.isGranted;
  }

  /// Programa aviso diario a [hour]:[minute] si hay turno abierto.
  Future<void> syncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
    required bool hasOpenShift,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await initialize();

    await cancelReminder();

    if (!enabled || !hasOpenShift) return;

    final granted = await ensurePermission();
    if (!granted) {
      LoggerService.info(
        'CashCloseReminderService',
        'Recordatorio no programado: permiso de notificación denegado',
      );
      return;
    }

    final scheduled = _nextInstanceOfTime(hour, minute);
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      'Cierre de caja',
      channelDescription: 'Recordatorio diario para cerrar el turno de caja',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id: _notificationId,
      title: 'Cierre de caja pendiente',
      body: 'Recuerda cerrar el turno de caja del día.',
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: _payloadCashShift,
    );

    LoggerService.info(
      'CashCloseReminderService',
      'Recordatorio programado a las $hour:${minute.toString().padLeft(2, '0')}',
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// Cancela la notificación programada.
  Future<void> cancelReminder() async {
    if (kIsWeb) return;
    if (!_initialized) return;
    await _plugin.cancel(id: _notificationId);
  }
}
