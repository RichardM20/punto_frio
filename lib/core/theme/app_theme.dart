import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/theme/app_design_colors.dart';
import 'package:punto_frio_donde_angel/core/utils/app/theme_utils.dart';

/// Tema centralizado de la app construido exclusivamente con [AppDesignColors].
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppDesignColors.background,

    chipTheme: ChipThemeData(
      backgroundColor: AppDesignColors.surface,
      shape: quickActionChipShape,
      selectedColor: AppDesignColors.primary,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: AppDesignColors.primary,
      foregroundColor: AppDesignColors.onPrimary,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: AppDesignColors.primary,
      foregroundColor: AppDesignColors.onSurface,
      iconTheme: IconThemeData(color: AppDesignColors.onPrimary),
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppDesignColors.onPrimary,
      ),
      elevation: 0,
    ),
    dividerColor: AppDesignColors.divider,
  );
}
