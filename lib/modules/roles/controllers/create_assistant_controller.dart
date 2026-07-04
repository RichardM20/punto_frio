import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

/// Alta de cuenta ayudante por el dueño.
class CreateAssistantController extends GetxController {
  static CreateAssistantController get to =>
      Get.find<CreateAssistantController>();

  CreateAssistantController({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;

  final RxBool isLoading = false.obs;

  Future<bool> createAssistant({
    required String name,
    required String email,
    required String password,
    String? defaultOperatingCashAccountId,
  }) async {
    if (name.trim().isEmpty || email.trim().isEmpty || password.length < 6) {
      CustomSnackbar.showFailure(
        const ValidationFailure(
          'Completa nombre, correo y contraseña (mín. 6 caracteres).',
        ),
      );
      return false;
    }

    try {
      isLoading.value = true;
      await _authRepository.createAssistantAccount(
        name: name.trim(),
        email: email.trim(),
        password: password,
        defaultOperatingCashAccountId: defaultOperatingCashAccountId,
      );
      LoggerService.success(
        'CreateAssistantController',
        'Ayudante creado: ${email.trim()}',
      );
      return true;
    } catch (e) {
      LoggerService.error('CreateAssistantController', 'Error al crear ayudante', e);
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
