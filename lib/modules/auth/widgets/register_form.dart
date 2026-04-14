import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import '../controllers/auth_controller.dart';

/// Ancho máximo del bloque de registro.
const double kRegisterFormMaxWidth = 450;

/// Formulario de registro: logo, campos y botón. El ancho queda acotado por [kRegisterFormMaxWidth].
///
/// En **web** el bloque va dentro de [Center]. En otros destinos se usa [Align] arriba-centro
/// sin centrado vertical completo.
class RegisterForm extends StatelessWidget {
  const RegisterForm({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.onRegister,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;

  /// Acción al pulsar «Registrarme» (p. ej. método `register` del [State] de [RegisterPage]).
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final auth = AuthController.to;

    final container = Container(
      constraints: const BoxConstraints(maxWidth: kRegisterFormMaxWidth),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            Image.asset(AssetsUtils.logo, width: 250, height: 250),
            const Text(
              'Únete a la gestión de inventario de cerveza más fácil',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            CustomTextField(
              controller: nameController,
              label: 'Nombre completo',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              icon: Icons.email_outlined,
              label: 'Correo electrónico',
            ),
            const SizedBox(height: 16),
            Obx(
              () => CustomTextField(
                controller: passwordController,
                obscureText: auth.isObscure.value,
                label: 'Contraseña (mínimo 6 caracteres)',
                icon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    auth.isObscure.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: auth.toggleObscure,
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => PrimaryButton(
                  icon: Icons.app_registration_outlined,
                  onPressed: auth.isLoading.value ? null : onRegister,
                  isLoading: auth.isLoading.value,
                  label: 'Registrarme',
                ),
              ),
            ),
            const SizedBox(height: 8),

            const AppVersionLabel(),
          ],
        ),
      ),
    );

    if (kIsWeb) {
      return Center(child: container);
    }
    return container;
  }
}
