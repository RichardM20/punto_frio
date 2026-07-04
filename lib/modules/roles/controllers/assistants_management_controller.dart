import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Lista y edición de caja menor asignada por ayudante.
class AssistantsManagementController extends GetxController {
  static AssistantsManagementController get to =>
      Get.find<AssistantsManagementController>();

  AssistantsManagementController({
    required UserProfileRepository userProfileRepository,
    required UserSessionStorageService userSessionStorage,
  }) : _userProfileRepository = userProfileRepository,
       _userSessionStorage = userSessionStorage;

  final UserProfileRepository _userProfileRepository;
  final UserSessionStorageService _userSessionStorage;

  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;
  final RxList<UserProfileModel> assistants = <UserProfileModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAssistants();
  }

  Future<void> loadAssistants() async {
    try {
      isLoading.value = true;
      final list = await _userProfileRepository.fetchAssistantsForOwner(
        _userSessionStorage.userId,
      );
      list.sort((a, b) => a.name.compareTo(b.name));
      assistants.assignAll(list);
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateOperatingCash({
    required String assistantUid,
    String? defaultOperatingCashAccountId,
  }) async {
    if (isSaving.value) return;

    isSaving.value = true;
    showBlockingLoadingDialog(
      title: 'Guardando…',
      subtitle: 'Actualizando la caja menor del ayudante.',
    );
    try {
      final updated =
          await _userProfileRepository.updateAssistantOperatingCashAccount(
        assistantUid: assistantUid,
        ownerUserId: _userSessionStorage.userId,
        defaultOperatingCashAccountId: defaultOperatingCashAccountId,
      );
      final index = assistants.indexWhere((a) => a.uid == assistantUid);
      if (index >= 0) {
        assistants[index] = updated;
        assistants.refresh();
      }
      CustomSnackbar.showSuccess(
        title: 'Ayudante actualizado',
        message: 'Caja menor asignada correctamente.',
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isSaving.value = false;
      dismissBlockingLoadingDialog();
    }
  }

  Future<void> updatePermissions({
    required String assistantUid,
    required Map<String, bool> permissions,
  }) async {
    if (isSaving.value) return;

    isSaving.value = true;
    showBlockingLoadingDialog(
      title: 'Guardando…',
      subtitle: 'Actualizando permisos del ayudante.',
    );
    try {
      final updated = await _userProfileRepository.updateAssistantPermissions(
        assistantUid: assistantUid,
        ownerUserId: _userSessionStorage.userId,
        permissions: permissions,
      );
      final index = assistants.indexWhere((a) => a.uid == assistantUid);
      if (index >= 0) {
        assistants[index] = updated;
        assistants.refresh();
      }
      CustomSnackbar.showSuccess(
        title: 'Permisos actualizados',
        message: 'Los accesos del ayudante se guardaron correctamente.',
      );
    } catch (e) {
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
    } finally {
      isSaving.value = false;
      dismissBlockingLoadingDialog();
    }
  }
}
