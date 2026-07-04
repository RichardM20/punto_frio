import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/core/release_notes/app_release_notes.dart';

/// Historial de novedades desde el catálogo embebido [AppReleaseNotes].
class ReleaseNotesHistoryController extends GetxController {
  static ReleaseNotesHistoryController get to =>
      Get.find<ReleaseNotesHistoryController>();

  ReleaseNotesHistoryController({Future<String> Function()? versionKeyProvider})
      : _versionKeyProvider = versionKeyProvider ?? AppVersionUtils.getVersionKey;

  final Future<String> Function() _versionKeyProvider;

  final RxBool isLoading = true.obs;
  final RxList<AppReleaseNote> notes = <AppReleaseNote>[].obs;
  final RxnString currentVersionKey = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      currentVersionKey.value = await _versionKeyProvider();
      notes.assignAll(AppReleaseNotes.catalogSortedDesc);
    } finally {
      isLoading.value = false;
    }
  }
}
