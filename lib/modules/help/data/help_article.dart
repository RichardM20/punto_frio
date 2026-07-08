import 'package:flutter/material.dart';
import 'package:punto_frio_donde_angel/core/auth/role_capabilities.dart';

/// Agrupación visible en la lista de ayuda.
enum HelpCategory {
  accountAccess('Cuenta y acceso'),
  navigation('Navegación'),
  inventory('Inventario'),
  quickActions('Acciones rápidas'),
  products('Productos'),
  sales('Ventas'),
  purchases('Compras'),
  debts('Fiados'),
  concepts('Conceptos');

  const HelpCategory(this.label);

  final String label;

  IconData get icon => switch (this) {
    HelpCategory.accountAccess => Icons.login_outlined,
    HelpCategory.navigation => Icons.menu_outlined,
    HelpCategory.inventory => Icons.inventory_2_outlined,
    HelpCategory.quickActions => Icons.flash_on_outlined,
    HelpCategory.products => Icons.grid_view_outlined,
    HelpCategory.sales => Icons.point_of_sale_outlined,
    HelpCategory.purchases => Icons.shopping_cart_outlined,
    HelpCategory.debts => Icons.receipt_long_outlined,
    HelpCategory.concepts => Icons.lightbulb_outline,
  };
}

/// Restricción de visibilidad según rol activo.
enum HelpAudience {
  everyone,
  manageFinancialAccounts,
  manageCashShift,
  accessDailyLending,
  accessSuppliers,
  accessOperationalExpenses,
  viewWeekSummary,
  createAssistants,
  createProducts,
  editProducts,
  registerPurchases,
  accessQuarterExtracts,
}

/// Artículo de ayuda in-app (catálogo estático).
class HelpArticle {
  const HelpArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.bodyParagraphs,
    required this.keywords,
    required this.category,
    this.audience = HelpAudience.everyone,
    this.illustrationAsset,
    this.illustrationCaption,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> bodyParagraphs;
  final List<String> keywords;
  final HelpCategory category;
  final HelpAudience audience;

  /// Ruta en `assets/help/` (captura del flujo).
  final String? illustrationAsset;

  /// Pie de foto / accesibilidad en diálogo ampliado.
  final String? illustrationCaption;

  bool get hasIllustration =>
      illustrationAsset != null && illustrationAsset!.isNotEmpty;
}

/// Indica si el artículo aplica al rol en sesión.
bool isHelpArticleVisible(HelpArticle article, RoleCapabilities caps) {
  return switch (article.audience) {
    HelpAudience.everyone => true,
    HelpAudience.manageFinancialAccounts => caps.canManageFinancialAccounts,
    HelpAudience.manageCashShift => caps.canManageCashShift,
    HelpAudience.accessDailyLending => caps.canAccessDailyLending,
    HelpAudience.accessSuppliers => caps.canAccessSuppliers,
    HelpAudience.accessOperationalExpenses => caps.canAccessOperationalExpenses,
    HelpAudience.viewWeekSummary => caps.canViewWeekSummary,
    HelpAudience.createAssistants => caps.canCreateAssistants,
    HelpAudience.createProducts => caps.canCreateProducts,
    HelpAudience.editProducts => caps.canEditProducts,
    HelpAudience.registerPurchases => caps.canRegisterPurchases,
    HelpAudience.accessQuarterExtracts => caps.canAccessQuarterExtracts,
  };
}
