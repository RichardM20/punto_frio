import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/roles/controllers/assistants_management_controller.dart';
import 'package:punto_frio_donde_angel/modules/roles/widgets/assistant_operating_cash_dropdown.dart';
import 'package:punto_frio_donde_angel/modules/roles/widgets/assistant_permissions_section.dart';

/// Dueño: asigna caja menor operativa a cada ayudante.
class AssistantsManagementPage extends GetView<AssistantsManagementController> {
  const AssistantsManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayudantes')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.assistants.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No hay ayudantes registrados. Crea uno desde Inventario → Crear ayudante.',
              style: AppDesignTextStyles.regularInter14(
                AppDesignColors.onSurfaceVariant,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.assistants.length,
          separatorBuilder: (_, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final assistant = controller.assistants[index];
            return _AssistantTile(
              assistant: assistant,
              isSaving: controller.isSaving.value,
              onCashChanged: (accountId) => controller.updateOperatingCash(
                assistantUid: assistant.uid,
                defaultOperatingCashAccountId: accountId,
              ),
              onPermissionsChanged: (permissions) =>
                  controller.updatePermissions(
                assistantUid: assistant.uid,
                permissions: permissions,
              ),
            );
          },
        );
      }),
    );
  }
}

class _AssistantTile extends StatelessWidget {
  const _AssistantTile({
    required this.assistant,
    required this.isSaving,
    required this.onCashChanged,
    required this.onPermissionsChanged,
  });

  final UserProfileModel assistant;
  final bool isSaving;
  final ValueChanged<String?> onCashChanged;
  final ValueChanged<Map<String, bool>> onPermissionsChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesignColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesignColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            assistant.name,
            style: AppDesignTextStyles.semiboldInter16(
              AppDesignColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            assistant.email,
            style: AppDesignTextStyles.regularInter12(
              AppDesignColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          AssistantPermissionsSection(
            assistant: assistant,
            isSaving: isSaving,
            onChanged: onPermissionsChanged,
          ),
          const SizedBox(height: 12),
          IgnorePointer(
            ignoring: isSaving,
            child: Opacity(
              opacity: isSaving ? 0.6 : 1,
              child: AssistantOperatingCashDropdown(
                value: assistant.defaultOperatingCashAccountId,
                onChanged: onCashChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
