import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/release_notes/stored_release_note.dart';

/// Estado del historial local de novedades de versión.
class ReleaseNotesHistoryController extends GetxController {
  ReleaseNotesHistoryController({ReleaseNotesService? releaseNotesService})
      : _releaseNotesService = releaseNotesService ?? ReleaseNotesService.instance;

  final ReleaseNotesService _releaseNotesService;

  final RxBool isLoading = true.obs;
  final RxList<StoredReleaseNote> notes = <StoredReleaseNote>[].obs;
  final RxnString currentVersionKey = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      currentVersionKey.value = await AppVersionUtils.getVersionKey();
      notes.assignAll(await _releaseNotesService.localHistory());
    } finally {
      isLoading.value = false;
    }
  }
}
