import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';

import '../controllers/auth_controller.dart';

/// Formulario de registro: logo, campos y botón.
///
/// Ancho acotado en vista ancha con [LayoutService.authFormMaxWidth]; padding según viewport.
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

    return ResponsiveScrollableForm(
      alignment: kIsWeb ? Alignment.center : Alignment.topCenter,
      narrowColumnMaxWidth: LayoutService.authFormMaxWidth,
      verticalPadding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset(AssetsUtils.logoT, width: 250, height: 250),
          Text(
            'Únete a la gestión de inventario de cerveza más fácil',
            textAlign: TextAlign.center,
            style: AppDesignTextStyles.semiboldInter18(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 32),
          CustomTextField(
            controller: nameController,
            labelText: 'Nombre completo',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            icon: Icons.email_outlined,
            labelText: 'Correo electrónico',
          ),
          const SizedBox(height: 16),
          Obx(
            () => CustomTextField(
              controller: passwordController,
              obscureText: auth.isObscure.value,
              labelText: 'Contraseña (mínimo 6 caracteres)',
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
    );
  }
}
