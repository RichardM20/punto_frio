import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/cash_shift/cash_shift_session.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find<AuthController>();

  final AuthRepository _authRepository;
  final UserSessionStorageService _userSessionStorageService;

  AuthController({
    required AuthRepository authRepository,
    required UserSessionStorageService userSessionStorageService,
  }) : _authRepository = authRepository,
       _userSessionStorageService = userSessionStorageService;

  final RxBool isLoading = false.obs;
  final RxBool isObscure = true.obs;

  @override
  void onInit() {
    super.onInit();
    _syncStoredSessionRole();
  }

  /// Alinea rol de sesión con Firestore (cuentas legacy → dueño si no hay perfil).
  Future<void> _syncStoredSessionRole() async {
    if (_userSessionStorageService.userId.isEmpty) return;
    try {
      await _authRepository.refreshStoredSessionRole();
    } catch (e) {
      LoggerService.error(
        'AuthController',
        'No se pudo sincronizar rol de sesión',
        e,
      );
    }
  }

  void toggleObscure() => isObscure.value = !isObscure.value;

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

  /// Registro público: la cuenta queda como dueño (`users.role = owner`).
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      if (!isValidRegister(name: name, email: email, password: password)) {
        return false;
      }

      LoggerService.info('AuthController', 'Registrando dueño: $email');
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

  Future<void> logout() async {
    LoggerService.info('AuthController', 'Cerrando sesión del usuario');
    await CashCloseReminderService.instance.cancelReminder();
    resetCashShiftOverdueGate();
    await _authRepository.logout();
    BusinessBrandingService.instance.clear();
    _userSessionStorageService.clear();
    InventoryBinding.clearUserSessionDependencies();
    LoggerService.success('AuthController', 'Sesión cerrada exitosamente');
  }

  bool isValidLogin({required String email, required String password}) =>
      email.isNotEmpty && password.isNotEmpty;

  bool isValidRegister({
    required String name,
    required String email,
    required String password,
  }) => name.isNotEmpty && email.isNotEmpty && password.length >= 6;
}
