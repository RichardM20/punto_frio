import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:punto_frio_donde_angel/core/core.dart';
import 'package:punto_frio_donde_angel/modules/inventory/products/navigation/configure_product_navigation.dart';
import 'package:punto_frio_donde_angel/modules/inventory/widgets/inventory_quick_actions_section.dart';
import 'package:punto_frio_donde_angel/modules/roles/navigation/assistants_management_navigation.dart';
import 'package:punto_frio_donde_angel/modules/roles/navigation/create_assistant_navigation.dart';

/// Acciones principales del home de inventario según permisos del rol.
List<InventoryQuickActionItem> inventoryHomePrimaryQuickActions(
  RoleCapabilities caps, {
  required bool hasOpenCashShift,
}) {
  return [
    InventoryQuickActionItem(
      label: 'Deudores',
      icon: Icons.receipt_long,
      onTap: () => Get.toNamed(Routes.DEBTS),
    ),
    if (caps.canManageCashShift)
      InventoryQuickActionItem(
        label: hasOpenCashShift ? 'Cerrar caja' : 'Abrir caja',
        icon: hasOpenCashShift
            ? Icons.point_of_sale_outlined
            : Icons.lock_open_outlined,
        onTap: () => Get.toNamed(Routes.CASH_SHIFT),
      ),
    if (caps.canViewWeekSummary)
      InventoryQuickActionItem(
        label: 'Semana a semana',
        icon: Icons.insights_outlined,
        onTap: () => Get.toNamed(Routes.WEEK_SUMMARY),
      ),
    if (caps.canViewInventoryPeriod)
      InventoryQuickActionItem(
        label: 'Arqueo de inventario',
        icon: Icons.fact_check_outlined,
        onTap: () => Get.toNamed(Routes.INVENTORY_PERIOD),
      ),
    if (caps.canCreateProducts)
      InventoryQuickActionItem(
        label: 'Añadir producto',
        icon: Icons.add_circle_outline,
        onTap: openConfigureProductPage,
      ),
  ];
}

/// Acciones secundarias del home de inventario según permisos del rol.
List<InventoryQuickActionItem> inventoryHomeSecondaryQuickActions(
  RoleCapabilities caps,
) {
  return [
    if (caps.canAccessSuppliers)
      InventoryQuickActionItem(
        label: 'Proveedores',
        icon: Icons.storefront_outlined,
        onTap: () => Get.toNamed(Routes.SUPPLIERS),
      ),
    if (caps.canAccessOperationalExpenses)
      InventoryQuickActionItem(
        label: 'Gastos',
        icon: Icons.payments_outlined,
        onTap: () => Get.toNamed(Routes.OPERATIONAL_EXPENSES),
      ),
    if (caps.canCreateAssistants) ...[
      InventoryQuickActionItem(
        label: 'Crear ayudante',
        icon: Icons.person_add_alt_1,
        onTap: openCreateAssistantPage,
      ),
      InventoryQuickActionItem(
        label: 'Gestionar ayudantes',
        icon: Icons.groups_outlined,
        onTap: openAssistantsManagementPage,
      ),
    ],
    if (caps.canAccessDailyLending)
      InventoryQuickActionItem(
        label: 'Cobra diario',
        icon: Icons.savings_outlined,
        onTap: () => Get.toNamed(Routes.DAILY_LENDING),
      ),
    if (caps.canAccessQuarterExtracts)
      InventoryQuickActionItem(
        label: 'Extractos',
        icon: Icons.summarize_outlined,
        onTap: () => Get.toNamed(Routes.QUARTER_EXTRACTS),
      ),
    if (caps.isOwner)
      InventoryQuickActionItem(
        label: 'Configuración',
        icon: Icons.settings_outlined,
        onTap: () => Get.toNamed(Routes.BUSINESS_SETTINGS),
      ),
  ];
}
