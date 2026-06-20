import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart' show SalesPage;
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';

/// Controlador para manejar la navegación principal de la app
class HomeController extends GetxController {
  HomeController({ReleaseNotesService? releaseNotesService})
      : _releaseNotesService = releaseNotesService ?? ReleaseNotesService.instance;

  static HomeController get to => Get.find<HomeController>();

  final ReleaseNotesService _releaseNotesService;

  /// Evita abrir el modal dos veces si [onReady] se re-ejecuta.
  bool _releaseNotesCheckScheduled = false;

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
      unawaited(showOverdueCashShiftDialogIfNeeded());
    });
  }

  void _scheduleReleaseNotesIfNeeded() {
    if (_releaseNotesCheckScheduled) return;
    _releaseNotesCheckScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybeShowReleaseNotes());
    });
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
