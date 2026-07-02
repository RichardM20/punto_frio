import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/roles/controllers/assistants_management_controller.dart';
import 'package:punto_frio_donde_angel/modules/roles/widgets/assistant_operating_cash_dropdown.dart';
import 'package:punto_frio_donde_angel/modules/roles/widgets/assistant_permissions_section.dart';

/// Dueño: asigna caja menor operativa y permisos a cada ayudante.
class AssistantsManagementPage extends StatefulWidget {
  const AssistantsManagementPage({super.key});

  @override
  State<AssistantsManagementPage> createState() =>
      _AssistantsManagementPageState();
}

class _AssistantsManagementPageState extends State<AssistantsManagementPage> {
  AssistantsManagementController get controller =>
      Get.find<AssistantsManagementController>();

  /// Acordeón: solo un ayudante expandido; `null` = todos cerrados.
  String? _expandedAssistantUid;

  void _onAssistantExpansionChanged(String uid, bool expanded) {
    setState(() {
      _expandedAssistantUid = expanded ? uid : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesignColors.background,
      appBar: AppBar(title: const Text('Ayudantes')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final assistants = controller.assistants;
        if (assistants.isEmpty) {
          return ResponsivePageWidth(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.groups_outlined,
                    size: 48,
                    color: AppDesignColors.onSurfaceVariantLight,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay ayudantes registrados',
                    textAlign: TextAlign.center,
                    style: AppDesignTextStyles.semiboldInter16(
                      AppDesignColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Crea uno desde Inventario → Crear ayudante. Luego podrás '
                    'definir su caja menor y permisos aquí.',
                    textAlign: TextAlign.center,
                    style: AppDesignTextStyles.regularInter14(
                      AppDesignColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final useAccordion = assistants.length > 1;

        return ResponsivePageWidth(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(0, 16, 0, 24),
            itemCount: assistants.length + (useAccordion ? 1 : 0),
            separatorBuilder: (_, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (useAccordion && index == 0) {
                return Text(
                  'Toca un ayudante para ver su caja menor y permisos. '
                  'Solo uno abierto a la vez.',
                  style: AppDesignTextStyles.regularInter13(
                    AppDesignColors.onSurfaceVariant,
                  ),
                );
              }

              final assistantIndex = useAccordion ? index - 1 : index;
              final assistant = assistants[assistantIndex];
              final content = _AssistantConfigContent(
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

              if (!useAccordion) {
                return _AssistantSingleCard(
                  assistant: assistant,
                  isSaving: controller.isSaving.value,
                  child: content,
                );
              }

              return ExpandableSectionCard(
                icon: Icons.person_outline,
                title: assistant.name,
                subtitle: assistant.email,
                showFooterButton: false,
                elevation: 1,
                isExpanded: _expandedAssistantUid == assistant.uid,
                onExpansionChanged: (expanded) =>
                    _onAssistantExpansionChanged(assistant.uid, expanded),
                trailing: controller.isSaving.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                child: content,
              );
            },
          ),
        );
      }),
    );
  }
}

/// Tarjeta única cuando solo hay un ayudante (sin acordeón).
class _AssistantSingleCard extends StatelessWidget {
  const _AssistantSingleCard({
    required this.assistant,
    required this.isSaving,
    required this.child,
  });

  final UserProfileModel assistant;
  final bool isSaving;
  final Widget child;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppDesignColors.primarySurface,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    Icons.person_outline,
                    color: AppDesignColors.primary,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      assistant.name,
                      style: AppDesignTextStyles.semiboldInter16(
                        AppDesignColors.onSurface,
                      ),
                    ),
                    Text(
                      assistant.email,
                      style: AppDesignTextStyles.regularInter13(
                        AppDesignColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSaving)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

/// Caja menor + permisos de un ayudante.
class _AssistantConfigContent extends StatelessWidget {
  const _AssistantConfigContent({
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.payments_outlined,
          title: 'Caja menor',
          subtitle: 'Cuenta de efectivo para cobros de este ayudante',
        ),
        const SizedBox(height: 10),
        IgnorePointer(
          ignoring: isSaving,
          child: Opacity(
            opacity: isSaving ? 0.6 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppDesignColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppDesignColors.borderSubtle),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: AssistantOperatingCashDropdown(
                  value: assistant.defaultOperatingCashAccountId,
                  onChanged: onCashChanged,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        AssistantPermissionsSection(
          assistant: assistant,
          isSaving: isSaving,
          onChanged: onPermissionsChanged,
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppDesignColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppDesignTextStyles.semiboldInter14(
                  AppDesignColors.onSurface,
                ),
              ),
              Text(
                subtitle,
                style: AppDesignTextStyles.regularInter12(
                  AppDesignColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
