import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final controller = AuthController.to;

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  @override
  void initState() {
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void register() async {
    final isRegister = await controller.register(
      name: nameController.text,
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
      appBar: AppBar(title: const Text('Crear Cuenta')),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 450),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Text(
                  'Únete a la gestión de inventario de cerveza más fácil',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 32),

                // Campo Nombre
                CustomTextField(
                  controller: nameController,
                  label: 'Nombre completo',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 16),

                // Campo Email
                CustomTextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  icon: Icons.email_outlined,
                  label: 'Correo electrónico',
                ),
                const SizedBox(height: 16),

                // Campo Password
                Obx(
                  () => CustomTextField(
                    controller: passwordController,
                    obscureText: controller.isObscure.value,
                    label: 'Contraseña (mínimo 6 caracteres)',
                    icon: Icons.lock_outline,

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
                const SizedBox(height: 32),

                // Botón Crear Cuenta
                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => PrimaryButton(
                      icon: Icons.app_registration_outlined,
                      onPressed: controller.isLoading.value ? null : register,
                      isLoading: controller.isLoading.value,
                      label: 'Registrarme',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
