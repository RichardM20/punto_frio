import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/constants/business_branding_constants.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/controllers/cash_close_reminder_controller.dart';

/// Preferencias del negocio: nombre en AppBar y recordatorio de cierre de caja.
class BusinessSettingsController extends GetxController {
  BusinessSettingsController({
    required UserProfileRepository userProfileRepository,
    CashCloseReminderService? reminderService,
  })  : _userProfileRepository = userProfileRepository,
        _reminderService =
            reminderService ?? CashCloseReminderService.instance;

  final UserProfileRepository _userProfileRepository;
  final CashCloseReminderService _reminderService;

  final nameController = TextEditingController();
  final isLoading = true.obs;
  final isSaving = false.obs;
  final reminderEnabled = true.obs;
  final reminderHour = 22.obs;
  final reminderMinute = 0.obs;

  bool get isOwner =>
      UserSessionStorageService.instance.role == AppRole.owner;

  String get ownerUid => UserSessionStorageService.instance.userId.trim();

  String get formattedReminderTime => formatReminderClockTimeEs(
        hour: reminderHour.value,
        minute: reminderMinute.value,
      );

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  Future<void> _loadSettings() async {
    isLoading.value = true;
    try {
      await BusinessBrandingService.instance.loadFromOwnerProfile(
        userProfileRepository: _userProfileRepository,
      );
      final stored = BusinessBrandingService.instance.storedBusinessDisplayName;
      nameController.text = stored.isEmpty
          ? BusinessBrandingService.instance.displayName
          : stored;

      if (isOwner) {
        final profile = await _userProfileRepository.getProfile(ownerUid);
        if (profile != null) {
          _applyReminderFromProfile(profile);
        }
      }
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      isLoading.value = false;
    }
  }

  void _applyReminderFromProfile(UserProfileModel profile) {
    final normalized = normalizeCashCloseReminderTime(
      hour: profile.cashCloseReminderHour,
      minute: profile.cashCloseReminderMinute,
    );
    reminderEnabled.value = profile.cashCloseReminderEnabled;
    reminderHour.value = normalized.$1;
    reminderMinute.value = normalized.$2;
  }

  void setReminderEnabled(bool value) {
    if (!isOwner || isSaving.value) return;
    reminderEnabled.value = value;
  }

  Future<void> pickReminderTime(BuildContext context) async {
    if (!isOwner || isSaving.value || !reminderEnabled.value) return;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: reminderHour.value,
        minute: reminderMinute.value,
      ),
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

    final normalized = normalizeCashCloseReminderTime(
      hour: picked.hour,
      minute: picked.minute,
    );
    reminderHour.value = normalized.$1;
    reminderMinute.value = normalized.$2;
  }

  String? _validateSettings() {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      return 'Indica un nombre para el negocio.';
    }
    if (name.length > kMaxBusinessDisplayNameLength) {
      return 'El nombre no puede superar $kMaxBusinessDisplayNameLength caracteres.';
    }
    if (isOwner &&
        reminderEnabled.value &&
        isCashCloseReminderMidnight(
          hour: reminderHour.value,
          minute: reminderMinute.value,
        )) {
      return cashCloseReminderMidnightNotAllowedMessage;
    }
    return null;
  }

  Future<void> save() async {
    if (!isOwner || isSaving.value) return;

    final validation = _validateSettings();
    if (validation != null) {
      CustomSnackbar.showFailure(ValidationFailure(validation));
      return;
    }

    final name = nameController.text.trim();

    Get.dialog<void>(
      const CustomLoadingDialog(
        body: AsyncLoadingDialogContent(
          title: 'Guardando…',
          subtitle: 'Actualizando la configuración del negocio.',
        ),
      ),
      barrierDismissible: false,
    );
    isSaving.value = true;
    try {
      await BusinessBrandingService.instance.updateAndPersist(
        name,
        userProfileRepository: _userProfileRepository,
      );

      final profile =
          await _userProfileRepository.updateCashCloseReminderSettings(
        ownerUid: ownerUid,
        enabled: reminderEnabled.value,
        hour: reminderHour.value,
        minute: reminderMinute.value,
      );
      _applyReminderFromProfile(profile);
      await _syncCashCloseReminderController(profile);

      if (Get.isDialogOpen == true) Get.back<void>();
      Get.back<void>();
      CustomSnackbar.showSuccess(
        title: 'Guardado',
        message: 'Configuración del negocio actualizada.',
      );
    } catch (e, stack) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e, stackTrace: stack));
    } finally {
      isSaving.value = false;
      if (Get.isDialogOpen == true) Get.back<void>();
    }
  }

  Future<void> _syncCashCloseReminderController(UserProfileModel profile) async {
    if (!Get.isRegistered<CashCloseReminderController>()) {
      await _reminderService.syncSchedule(
        enabled: reminderEnabled.value,
        hour: reminderHour.value,
        minute: reminderMinute.value,
        hasOpenShift: false,
      );
      return;
    }

    final reminder = CashCloseReminderController.to;
    reminder.enabled.value = profile.cashCloseReminderEnabled;
    final normalized = normalizeCashCloseReminderTime(
      hour: profile.cashCloseReminderHour,
      minute: profile.cashCloseReminderMinute,
    );
    reminder.hour.value = normalized.$1;
    reminder.minute.value = normalized.$2;
    await reminder.syncNotificationSchedule();
  }
}
