import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find<AuthController>();

  final AuthRepository _authRepository;
  final UserSessionStorageService _userSessionStorageService;

  AuthController({
    required AuthRepository authRepository,
    required UserSessionStorageService userSessionStorageService,
  }) : _authRepository = authRepository,
       _userSessionStorageService = userSessionStorageService;

  // Observables para la UI
  final RxBool isLoading = false.obs;
  final RxBool isObscure = true.obs; // Para mostrar/ocultar contraseña

  /// Alternar visibilidad de contraseña
  void toggleObscure() => isObscure.value = !isObscure.value;

  /// Lógica de Inicio de Sesión
  Future<bool> login({required String email, required String password}) async {
    try {
      if (!isValidLogin(email: email, password: password)) {
        CustomSnackbar.showFailure(
          ValidationFailure('Email y contraseña no válidos'),
        );

        return false;
      }

      LoggerService.info('AuthController', 'Iniciando sesión para: $email');
      isLoading.value = true;
      await _authRepository.login(email, password);
      LoggerService.success(
        'AuthController',
        'Usuario autenticado exitosamente',
      );

      return true;
    } catch (e) {
      LoggerService.error('AuthController', 'Error en login', e);
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Lógica de Registro
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      if (!isValidRegister(name: name, email: email, password: password)) {
        return false;
      }

      LoggerService.info('AuthController', 'Registrando nuevo usuario: $email');
      isLoading.value = true;
      await _authRepository.signUp(
        AuthModel(
          name: name.trim(),
          email: email.trim(),
          password: password.trim(),
        ),
      );

      LoggerService.success(
        'AuthController',
        'Usuario registrado exitosamente: $email',
      );
      CustomSnackbar.showSuccess(
        title: '¡Bienvenido!',
        message: 'Cuenta creada correctamente',
      );

      return true;
    } catch (e) {
      LoggerService.error('AuthController', 'Error en registro', e);
      CustomSnackbar.showFailure(FailureMapper.fromAny(e));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Cierra sesión en Firebase y limpia dependencias de inventario/ventas del GetX.
  Future<void> logout() async {
    LoggerService.info('AuthController', 'Cerrando sesión del usuario');
    await _authRepository.logout();
    _userSessionStorageService.clear();
    InventoryBinding.clearUserSessionDependencies();
    LoggerService.success('AuthController', 'Sesión cerrada exitosamente');
  }

  /// Comprueba email y contraseña no vacíos antes de [login].
  bool isValidLogin({required String email, required String password}) =>
      email.isNotEmpty && password.isNotEmpty;

  /// Comprueba nombre, email y contraseña (mín. 6 caracteres) antes de [register].
  bool isValidRegister({
    required String name,
    required String email,
    required String password,
  }) => name.isNotEmpty && email.isNotEmpty && password.length >= 6;
}
