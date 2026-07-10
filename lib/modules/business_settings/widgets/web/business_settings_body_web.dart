import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/controllers/business_settings_controller.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_branding_section.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_cash_reminder_section.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_logout_section.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_save_button.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_section_card.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/web/business_settings_actions_panel.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/web/business_settings_web_header.dart';

/// Cuerpo web de [BusinessSettingsPage] para escritorio ancho.
class BusinessSettingsBodyWeb extends GetView<BusinessSettingsController> {
  const BusinessSettingsBodyWeb({super.key});

  static const double _sidePanelBreakpoint = 1000;
  static const double _twoColumnBreakpoint = 900;
  static const double _sidePanelWidth = 320;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final useSidePanel = constraints.maxWidth >= _sidePanelBreakpoint;
          final useTwoColumns =
              controller.isOwner &&
              constraints.maxWidth >= _twoColumnBreakpoint;

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BusinessSettingsWebHeader(),
                const SizedBox(height: 24),
                if (useSidePanel)
                  _SidePanelLayout(useTwoColumns: useTwoColumns)
                else if (useTwoColumns)
                  const _TwoColumnWithActionsLayout()
                else
                  const _SingleColumnLayout(),
              ],
            ),
          );
        },
      );
    });
  }
}

class _SidePanelLayout extends GetView<BusinessSettingsController> {
  const _SidePanelLayout({required this.useTwoColumns});

  final bool useTwoColumns;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: useTwoColumns
              ? const _TwoColumnLayout()
              : const _SettingsSectionsColumn(),
        ),
        const SizedBox(width: 24),
        SizedBox(
          width: BusinessSettingsBodyWeb._sidePanelWidth,
          child: const BusinessSettingsSectionCard(
            child: BusinessSettingsActionsPanel(),
          ),
        ),
      ],
    );
  }
}

class _TwoColumnWithActionsLayout extends StatelessWidget {
  const _TwoColumnWithActionsLayout();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TwoColumnLayout(),
        SizedBox(height: 24),
        BusinessSettingsSaveButton(),
        SizedBox(height: 24),
        BusinessSettingsLogoutSection(),
      ],
    );
  }
}

class _TwoColumnLayout extends GetView<BusinessSettingsController> {
  const _TwoColumnLayout();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: BusinessSettingsSectionCard(
            child: BusinessSettingsBrandingSection(),
          ),
        ),
        const SizedBox(width: 20),
        const Expanded(
          child: BusinessSettingsSectionCard(
            child: BusinessSettingsCashReminderSection(),
          ),
        ),
      ],
    );
  }
}

class _SettingsSectionsColumn extends GetView<BusinessSettingsController> {
  const _SettingsSectionsColumn();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BusinessSettingsSectionCard(
          child: BusinessSettingsBrandingSection(),
        ),
        if (controller.isOwner) ...[
          const SizedBox(height: 20),
          const BusinessSettingsSectionCard(
            child: BusinessSettingsCashReminderSection(),
          ),
        ],
      ],
    );
  }
}

class _SingleColumnLayout extends GetView<BusinessSettingsController> {
  const _SingleColumnLayout();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SettingsSectionsColumn(),
        if (controller.isOwner) ...[
          const SizedBox(height: 24),
          const BusinessSettingsSaveButton(),
        ],
        const SizedBox(height: 24),
        const BusinessSettingsLogoutSection(),
      ],
    );
  }
}
