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

  // Controladores de texto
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
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 450),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo o Icono
                const Icon(Icons.ac_unit, size: 80, color: Colors.blue),
                const SizedBox(height: 16),
                const Text(
                  'Inventario de Cerveza',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),

                // Campo Email
                CustomTextField(
                  controller: emailController,
                  label: 'Correo electrónico',
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 16),

                // Campo Password
                Obx(
                  () => CustomTextField(
                    label: 'Contraseña',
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

                // Botón Entrar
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
