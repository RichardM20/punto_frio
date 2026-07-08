import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_shift_controller.dart';

/// Preferencias del recordatorio de cierre y sincronización con notificaciones locales.
class CashCloseReminderController extends GetxController {
  static CashCloseReminderController get to =>
      Get.find<CashCloseReminderController>();

  CashCloseReminderController({
    required UserProfileRepository userProfileRepository,
    required UserSessionStorageService userSessionStorage,
    CashCloseReminderService? reminderService,
  }) : _userProfileRepository = userProfileRepository,
       _userSessionStorage = userSessionStorage,
       _reminderService = reminderService ?? CashCloseReminderService.instance;

  final UserProfileRepository _userProfileRepository;
  final UserSessionStorageService _userSessionStorage;
  final CashCloseReminderService _reminderService;

  final RxBool enabled = true.obs;
  final RxInt hour = 22.obs;
  final RxInt minute = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  Worker? _openShiftWorker;
  bool _preferencesLoaded = false;
  Future<void>? _loadPreferencesFuture;

  bool get isOwner => _userSessionStorage.role == AppRole.owner;

  bool get preferencesLoaded => _preferencesLoaded;

  String get ownerUid => _userSessionStorage.userId.trim();

  String get formattedTime =>
      formatReminderClockTimeEs(hour: hour.value, minute: minute.value);

  @override
  void onInit() {
    super.onInit();
    if (isOwner) {
      unawaited(ensurePreferencesLoaded());
    }
    _bindOpenShiftSync();
  }

  @override
  void onClose() {
    _openShiftWorker?.dispose();
    super.onClose();
  }

  void _bindOpenShiftSync() {
    if (!Get.isRegistered<CashShiftController>()) return;
    _openShiftWorker = ever<CashShiftModel?>(
      CashShiftController.to.currentOpenShift,
      (_) => unawaited(syncNotificationSchedule()),
    );
  }

  /// Espera la carga de prefs del dueño (p. ej. antes del gate del home).
  Future<void> ensurePreferencesLoaded() async {
    if (!isOwner || _preferencesLoaded) return;
    _loadPreferencesFuture ??= loadPreferences();
    await _loadPreferencesFuture;
  }

  /// Carga preferencias del dueño desde Firestore.
  Future<void> loadPreferences() async {
    if (!isOwner) return;
    try {
      isLoading.value = true;
      final profile = await _userProfileRepository.getProfile(ownerUid);
      if (profile == null) return;
      _applyProfile(profile);
      await syncNotificationSchedule();
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      _preferencesLoaded = true;
      isLoading.value = false;
    }
  }

  void _applyProfile(UserProfileModel profile) {
    final normalized = normalizeCashCloseReminderTime(
      hour: profile.cashCloseReminderHour,
      minute: profile.cashCloseReminderMinute,
    );
    enabled.value = profile.cashCloseReminderEnabled;
    hour.value = normalized.$1;
    minute.value = normalized.$2;
  }

  Future<void> setEnabled(bool value) async {
    if (!isOwner || isSaving.value) return;
    final previous = enabled.value;
    enabled.value = value;
    final ok = await _persistPreferences();
    if (!ok) {
      enabled.value = previous;
      return;
    }
    await syncNotificationSchedule();
  }

  Future<void> setTime({required int newHour, required int newMinute}) async {
    if (!isOwner || isSaving.value) return;
    if (isCashCloseReminderMidnight(hour: newHour, minute: newMinute)) {
      CustomSnackbar.showFailure(
        const ValidationFailure(cashCloseReminderMidnightNotAllowedMessage),
      );
      return;
    }
    final normalized = normalizeCashCloseReminderTime(
      hour: newHour,
      minute: newMinute,
    );
    final previousHour = hour.value;
    final previousMinute = minute.value;
    hour.value = normalized.$1;
    minute.value = normalized.$2;
    final ok = await _persistPreferences();
    if (!ok) {
      hour.value = previousHour;
      minute.value = previousMinute;
      return;
    }
    await syncNotificationSchedule();
  }

  Future<void> pickTime(BuildContext context) async {
    if (!enabled.value || isSaving.value) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour.value, minute: minute.value),
      helpText: 'Hora del recordatorio',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (picked == null) return;
    if (isCashCloseReminderMidnight(
      hour: picked.hour,
      minute: picked.minute,
    )) {
      CustomSnackbar.showFailure(
        const ValidationFailure(cashCloseReminderMidnightNotAllowedMessage),
      );
      return;
    }
    await setTime(newHour: picked.hour, newMinute: picked.minute);
  }

  Future<bool> _persistPreferences() async {
    try {
      isSaving.value = true;
      final profile = await _userProfileRepository.updateCashCloseReminderSettings(
        ownerUid: ownerUid,
        enabled: enabled.value,
        hour: hour.value,
        minute: minute.value,
      );
      _applyProfile(profile);
      return true;
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  /// Programa o cancela la notificación según turno abierto y preferencias del dueño.
  Future<void> syncNotificationSchedule() async {
    if (!isOwner) {
      if (!Get.isRegistered<CashShiftController>()) return;
      final hasOpenShift = CashShiftController.to.hasOpenShift;
      if (!hasOpenShift) {
        await _reminderService.cancelReminder();
      }
      return;
    }
    final hasOpenShift = Get.isRegistered<CashShiftController>() &&
        CashShiftController.to.hasOpenShift;
    await _reminderService.syncSchedule(
      enabled: enabled.value,
      hour: hour.value,
      minute: minute.value,
      hasOpenShift: hasOpenShift,
    );
  }

  /// Si debe mostrarse el banner en inventario (web).
  bool get shouldShowInventoryBanner {
    if (!Get.isRegistered<CashShiftController>()) return false;
    final shift = CashShiftController.to;
    if (shift.isShiftOverdue) return true;
    if (!isOwner) return false;
    return shouldShowCashCloseReminderBanner(
      hasOpenShift: shift.hasOpenShift,
      isShiftOverdue: shift.isShiftOverdue,
      reminderEnabled: enabled.value,
      reminderHour: hour.value,
      reminderMinute: minute.value,
    );
  }

  bool get isOverdueBanner {
    if (!Get.isRegistered<CashShiftController>()) return false;
    return CashShiftController.to.isShiftOverdue;
  }

  String? get overdueDateLabel => Get.isRegistered<CashShiftController>()
      ? CashShiftController.to.overdueShiftDateLabel
      : null;
}
