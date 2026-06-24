import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/roles/controllers/create_assistant_controller.dart';
import 'package:punto_frio_donde_angel/modules/roles/widgets/assistant_operating_cash_dropdown.dart';

/// Formulario para que el dueño cree una cuenta de ayudante.
class CreateAssistantPage extends StatefulWidget {
  const CreateAssistantPage({super.key});

  @override
  State<CreateAssistantPage> createState() => _CreateAssistantPageState();
}

class _CreateAssistantPageState extends State<CreateAssistantPage> {
  late final CreateAssistantController controller;
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  String? _defaultOperatingCashAccountId;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CreateAssistantController>();
    nameController = TextEditingController();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await controller.createAssistant(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      defaultOperatingCashAccountId: _defaultOperatingCashAccountId,
    );
    if (ok && mounted) Get.back<bool>(result: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear ayudante')),
      body: ResponsiveScrollableForm(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'El ayudante podrá vender, ver inventario y gestionar fiados. '
              'No tendrá acceso a finanzas ni edición de productos.',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: nameController,
              labelText: 'Nombre',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: emailController,
              labelText: 'Correo electrónico',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            CustomTextField(
              controller: passwordController,
              labelText: 'Contraseña inicial',
              icon: Icons.lock_outline,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            AssistantOperatingCashDropdown(
              value: _defaultOperatingCashAccountId,
              onChanged: (value) =>
                  setState(() => _defaultOperatingCashAccountId = value),
            ),
            const SizedBox(height: 8),
            Text(
              'El ayudante solo podrá cobrar en efectivo en esta caja cuando esté abierta en el turno del día.',
              style: AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => PrimaryButton(
                label: 'Crear cuenta ayudante',
                icon: Icons.person_add_alt_1,
                isLoading: controller.isLoading.value,
                onPressed: controller.isLoading.value ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
