import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_deding_text_styles.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/app/app_version_utils.dart';

/// Texto ligero para exponer la versión activa de la app.
class AppVersionLabel extends StatelessWidget {
  const AppVersionLabel({super.key, this.style});

  /// Si es null, se usa un gris neutro (p. ej. sobre fondos claros).
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: AppVersionUtils.getVersionLabel(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final versionLabel = snapshot.data;
        if (versionLabel == null || versionLabel.isEmpty) {
          return const SizedBox.shrink();
        }
        return Text(
          versionLabel,
          textAlign: TextAlign.center,
          style:
              style ??
              AppDesignTextStyles.regularInter12(
                AppDesignColors.onSurfaceVariant,
              ),
        );
      },
    );
  }
}
