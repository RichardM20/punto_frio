import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart' show SalesPage;
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';

/// Controlador para manejar la navegación principal de la app
class HomeController extends GetxController {
  HomeController({
    ReleaseNotesService? releaseNotesService,
    LegacyProductMigrationPromptService? migrationPromptService,
  })  : _releaseNotesService =
            releaseNotesService ?? ReleaseNotesService.instance,
        _migrationPromptService = migrationPromptService ??
            LegacyProductMigrationPromptService.instance;

  static HomeController get to => Get.find<HomeController>();

  final ReleaseNotesService _releaseNotesService;
  final LegacyProductMigrationPromptService _migrationPromptService;

  /// Evita abrir el modal dos veces si [onReady] se re-ejecuta.
  bool _releaseNotesCheckScheduled = false;
  bool _migrationPromptCheckScheduled = false;

  // Índice de la pestaña seleccionada
  final RxInt currentIndex = 0.obs;

  @override
  void onReady() {
    super.onReady();
    _scheduleReleaseNotesIfNeeded();
    _scheduleCashShiftReminderNavigation();
  }

  void _scheduleCashShiftReminderNavigation() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      CashCloseReminderService.instance.consumePendingNavigation();
      unawaited(showCashShiftCloseGateDialogIfNeeded());
    });
  }

  void _scheduleReleaseNotesIfNeeded() {
    if (_releaseNotesCheckScheduled) return;
    _releaseNotesCheckScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybeShowReleaseNotesAndMigrationPrompt());
    });
  }

  /// Novedades de versión y, si aplica, migración obligatoria de productos.
  Future<void> _maybeShowReleaseNotesAndMigrationPrompt() async {
    await _maybeShowReleaseNotes();
    await _maybeShowLegacyProductMigrationPrompt();
  }

  /// Muestra novedades de la versión actual una sola vez por clave `X.Y.Z+build`.
  Future<void> _maybeShowReleaseNotes() async {
    if (!await _releaseNotesService.shouldShowReleaseNotes()) return;
    final note = await _releaseNotesService.releaseNotesForCurrentVersion();
    if (note == null) return;

    await showReleaseNotesDialog(
      note: note,
      onAcknowledged: _releaseNotesService.markReleaseNotesSeen,
    );
  }

  /// Modal bloqueante una vez por versión para migrar productos legacy.
  Future<void> _maybeShowLegacyProductMigrationPrompt() async {
    if (_migrationPromptCheckScheduled) return;
    _migrationPromptCheckScheduled = true;
    if (!await _migrationPromptService.shouldShowForcedPrompt()) return;

    await showLegacyProductMigrationDialog(
      onCompleted: _migrationPromptService.markPromptCompleted,
    );
  }

  /// Cambia la pantalla activa del shell (`0` inventario … `3` compras).
  void changeToScreen(int screenIndex) {
    LoggerService.debug('HomeController', 'Cambiando a pantalla: $screenIndex');
    if (screenIndex == 2) {
      Get.to(() => const SalesPage());
      return;
    }
    currentIndex.value = screenIndex;
  }
}
