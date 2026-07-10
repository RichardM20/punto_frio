import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/controllers/business_settings_controller.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/business_settings_body_mobile.dart';
import 'package:punto_frio_donde_angel/modules/business_settings/widgets/web/business_settings_body_web.dart';

/// Configuración del negocio (nombre, caja y preferencias del dueño).
class BusinessSettingsPage extends GetView<BusinessSettingsController> {
  const BusinessSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScaffold(
      title: 'Configuración',
      bodyMobile: BusinessSettingsBodyMobile(),
      bodyWeb: BusinessSettingsBodyWeb(),
    );
  }
}
