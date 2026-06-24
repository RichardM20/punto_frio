import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controller = AuthController.to;

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async {
    final isRegister = await controller.login(
      email: emailController.text,
      password: passwordController.text,
    );
    if (isRegister) {
      Get.offAllNamed(Routes.HOME);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveScrollableForm(
        alignment: kIsWeb ? Alignment.center : Alignment.topCenter,
        narrowColumnMaxWidth: LayoutService.authFormMaxWidth,
        verticalPadding: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset(AssetsUtils.logoT, width: 250, height: 250),
            CustomTextField(
              controller: emailController,
              labelText: 'Correo electrónico',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            Obx(
              () => CustomTextField(
                labelText: 'Contraseña',
                icon: Icons.lock_outline,
                controller: passwordController,
                obscureText: controller.isObscure.value,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isObscure.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: controller.toggleObscure,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: Obx(
                () => PrimaryButton(
                  icon: Icons.login_outlined,
                  onPressed: controller.isLoading.value ? null : login,
                  label: 'Iniciar sesión',
                  isLoading: controller.isLoading.value,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Get.toNamed(Routes.REGISTER),
              child: const Text('¿No tienes cuenta? Regístrate aquí'),
            ),
            const AppVersionLabel(),
          ],
        ),
      ),
    );
  }
}
