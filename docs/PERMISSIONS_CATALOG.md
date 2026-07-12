# Catálogo de permisos por módulo

Referencia de cada clave en Firestore `users/{uid}.permissions` (`true` = concedido).

- **Código fuente del catálogo:** `lib/core/auth/app_permission.dart` (`AppPermission`)
- **Capacidades en runtime:** `RoleCapabilities` / `AuthorizationService`
- **Gestión (solo ayudantes):** Inventario → Gestionar ayudantes → switches (`AssistantPermissionsSection`)
- **Dueño:** mapa completo en Firestore (todos `true` al bootstrap); no editable desde la app

---

## Resumen rápido

| Clave Firestore | Módulo principal | Pestaña / acceso en app |
|-----------------|------------------|-------------------------|
| `view_inventory` | Inventario + Productos | Home → Inventario, Productos |
| `operate_sales_and_debts` | Ventas + Fiados | Home → Ventas; acceso Deudores |
| `manage_cash_shift` | Cierre de caja | Acceso rápido; `Routes.CASH_SHIFT` |
| `create_products` | Productos (alta) | FAB / «Añadir producto»; `CONFIGURE_PRODUCT` |
| `edit_products` | Productos (edición) | Editar tarjeta; migración legacy |
| `delete_products` | Productos (baja) | *Reservado — sin UI cableada aún* |
| `manage_financial_accounts` | Cuentas financieras | Panel Cuentas; transferencias y créditos |
| `register_purchases` | Compras | Home → Compras |
| `access_suppliers` | Proveedores | Acceso rápido; `Routes.SUPPLIERS` |
| `access_operational_expenses` | Gastos operativos | Acceso rápido; `Routes.OPERATIONAL_EXPENSES` |
| `view_week_summary` | Semana a semana | Acceso rápido; `Routes.WEEK_SUMMARY` |
| `create_assistants` | Ayudantes | Crear / gestionar ayudantes |
| `access_daily_lending` | Cobra diarios | Acceso rápido; rutas `DAILY_LENDING_*` |
| `access_quarter_extracts` | Extractos trimestrales | Acceso rápido; `Routes.QUARTER_EXTRACTS` |

---

## Operación

### `view_inventory`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.viewInventory` |
| **Etiqueta UI (gestión)** | Ver inventario |
| **Módulo** | Inventario + listado de productos |
| **Pantallas** | `InventoryPage`, `ProductsPage` (pestañas Home) |
| **Rutas** | Shell Home (`kHomeScreenInventory`, `kHomeScreenProducts`) |
| **Qué habilita** | Ver stock, listado y detalle de productos en lectura |
| **Middleware / rutas** | Sin `PermissionMiddleware` dedicado hoy |
| **Default ayudante** | `true` (legacy) |

---

### `operate_sales_and_debts`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.operateSalesAndDebts` |
| **Etiqueta UI** | Ventas y fiados |
| **Módulo** | Ventas + Fiados / deudas |
| **Pantallas** | `SalesPage`, `DebtsPage`, `CreateDebtPage`, `DebtDetailPage`, `DebtorDebtsPage` |
| **Rutas** | Home → Ventas; `Routes.DEBTS`, `DEBT_CREATE`, `DEBT_DETAIL`, `DEBTOR_DEBTS` |
| **Qué habilita** | Registrar ventas, crear fiados, abonos y consultar deudores |
| **Middleware / rutas** | Solo `AuthMiddleware` en fiados (sin gate por permiso aún) |
| **Default ayudante** | `true` (legacy) |

---

### `manage_cash_shift`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.manageCashShift` |
| **Etiqueta UI** | Cierre de caja |
| **Módulo** | Cierre de caja (turnos) |
| **Pantallas** | `CashShiftPage`, wizard de cierre, recordatorio de cierre |
| **Rutas** | `Routes.CASH_SHIFT` |
| **Qué habilita** | Abrir/cerrar turno, arqueo, diálogos de turno requerido, banner de cierre pendiente |
| **Archivos clave** | `cash_shift_session.dart`, `CashShiftController`, `CashShiftReminderBanner` |
| **Middleware / rutas** | `AuthMiddleware` |
| **Default ayudante** | `true` (legacy) |

---

### `access_daily_lending`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.accessDailyLending` |
| **Etiqueta UI** | Cobra diarios |
| **Módulo** | Cobra diarios (préstamos con interés) |
| **Pantallas** | `DailyLendingPage`, `BorrowerLoansPage`, `CreateLoanPage`, `LoanDetailPage` |
| **Rutas** | `DAILY_LENDING`, `BORROWER_LOANS`, `DAILY_LOAN_CREATE`, `DAILY_LOAN_DETAIL` |
| **Qué habilita** | Acceso rápido en inventario y navegación al módulo completo |
| **Middleware / rutas** | `dailyLendingMiddleware` (`PermissionMiddleware`) |
| **Doc módulo** | [`MODULE_DAILY_LENDING.md`](MODULE_DAILY_LENDING.md) |
| **Default ayudante** | `false` |

---

## Inventario (productos)

### `create_products`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.createProducts` |
| **Etiqueta UI** | Crear productos |
| **Módulo** | Productos — alta |
| **Pantallas** | `ProductsPage` (FAB), `InventoryPage` («Añadir producto»), `CreateProductPage` |
| **Rutas** | `CONFIGURE_PRODUCT` |
| **Qué habilita** | Botón añadir producto y flujo de configuración inicial |
| **Archivos clave** | `product_configure_controller.dart`, `configure_product_navigation.dart` |
| **Default ayudante** | `false` |

---

### `edit_products`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.editProducts` |
| **Etiqueta UI** | Editar productos |
| **Módulo** | Productos — edición |
| **Pantallas** | `ProductsPage` (tap en tarjeta), migración legacy |
| **Rutas** | `CONFIGURE_PRODUCT_EDIT` |
| **Qué habilita** | Abrir ficha de producto, migrar productos legacy, modal de migración forzada |
| **Archivos clave** | `run_legacy_product_migration.dart`, `legacy_product_migration_prompt_service.dart` |
| **Default ayudante** | `false` |

---

### `delete_products`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.deleteProducts` |
| **Etiqueta UI** | Eliminar productos |
| **Módulo** | Productos — baja |
| **Pantallas** | *Pendiente de cablear en UI* |
| **Qué habilita** | Capacidad definida en `RoleCapabilities`; sin pantalla/acción expuesta aún |
| **Default ayudante** | `false` |

---

## Finanzas

### `manage_financial_accounts`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.manageFinancialAccounts` |
| **Etiqueta UI** | Gestionar cuentas |
| **Módulo** | Cuentas financieras |
| **Pantallas** | `FinancialAccountsSection` (panel superior en inventario), diálogos crear/editar/eliminar cuenta |
| **Rutas** | `BALANCE_TRANSFER`, `BALANCE_TRANSFER_HISTORY`, `ACCOUNT_BALANCE_CREDIT`, `ACCOUNT_BALANCE_CREDIT_HISTORY` |
| **Qué habilita** | Crear/editar/eliminar cuentas; operaciones de transferencia e ingreso de saldo (según ruta) |
| **Archivos clave** | `financial_accounts_controller.dart`, `financial_accounts_section.dart` |
| **Nota** | Chips «Recargar cuenta» / «Transferir» visibles sin gate adicional; rutas financieras usan `ownerOnlyMiddleware` hoy |
| **Default ayudante** | `false` |

---

### `register_purchases`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.registerPurchases` |
| **Etiqueta UI** | Registrar compras |
| **Módulo** | Compras |
| **Pantallas** | `PurchasePage` |
| **Rutas** | Pestaña Home Compras; `PURCHASE_DETAIL` |
| **Qué habilita** | Mostrar pestaña **Compras** en navegación principal (`homeNavDestinationsFor`) |
| **Default ayudante** | `false` |

---

### `access_suppliers`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.accessSuppliers` |
| **Etiqueta UI** | Proveedores |
| **Módulo** | Proveedores |
| **Pantallas** | `SuppliersPage`, `CreateSupplierPage`, `SupplierDetailPage` |
| **Rutas** | `SUPPLIERS`, `SUPPLIER_CREATE`, `SUPPLIER_DETAIL` |
| **Qué habilita** | Acceso rápido «Proveedores» en inventario |
| **Middleware / rutas** | `ownerOnlyMiddleware` (rol dueño) — conviene alinear a este permiso |
| **Default ayudante** | `false` |

---

### `access_operational_expenses`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.accessOperationalExpenses` |
| **Etiqueta UI** | Gastos operativos |
| **Módulo** | Gastos operativos |
| **Pantallas** | `OperationalExpensesPage`, registro de gasto (sheet) |
| **Rutas** | `OPERATIONAL_EXPENSES` |
| **Qué habilita** | Acceso rápido «Gastos» en inventario |
| **Middleware / rutas** | `ownerOnlyMiddleware` hoy |
| **Default ayudante** | `false` |

---

### `view_week_summary`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.viewWeekSummary` |
| **Etiqueta UI** | Semana a semana |
| **Módulo** | Resumen operativo semanal |
| **Pantallas** | `WeekSummaryPage`, historial retiros ganancia dueño |
| **Rutas** | `WEEK_SUMMARY`, `OWNER_PROFIT_DISPOSITION_HISTORY` |
| **Qué habilita** | Acceso rápido «Semana a semana» |
| **Middleware / rutas** | `ownerOnlyMiddleware` en rutas relacionadas |
| **Doc módulo** | [`MODULE_WEEK_SUMMARY.md`](MODULE_WEEK_SUMMARY.md) |
| **Default ayudante** | `false` |

---

### `access_quarter_extracts`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.accessQuarterExtracts` |
| **Etiqueta UI** | Extractos trimestrales |
| **Módulo** | Extractos trimestrales PDF (ventas y compras) |
| **Pantallas** | `QuarterExtractsPage` |
| **Rutas** | `Routes.QUARTER_EXTRACTS` |
| **Qué habilita** | Acceso rápido «Extractos»; exportar PDF por trimestre calendario |
| **Middleware / rutas** | `quarterExtractsMiddleware` (`PermissionMiddleware`) |
| **Doc módulo** | [`MODULE_QUARTER_EXTRACTS.md`](MODULE_QUARTER_EXTRACTS.md) |
| **Default ayudante** | `false` |

---

## Administración

### `create_assistants`

| Campo | Valor |
|-------|--------|
| **Enum Dart** | `AppPermission.createAssistants` |
| **Etiqueta UI** | Gestionar ayudantes |
| **Módulo** | Roles / ayudantes |
| **Pantallas** | `CreateAssistantPage`, `AssistantsManagementPage` |
| **Rutas** | `CREATE_ASSISTANT`, `ASSISTANTS_MANAGEMENT` |
| **Qué habilita** | Accesos «Crear ayudante» y «Gestionar ayudantes»; editar permisos y caja menor del equipo |
| **Middleware / rutas** | `ownerOnlyMiddleware` |
| **Default ayudante** | `false` |

---

## Defaults al crear ayudante

Al dar de alta un ayudante o si falta el mapa en Firestore, estos permisos quedan en `true` (resto en `false`):

- `view_inventory`
- `operate_sales_and_debts`
- `manage_cash_shift`

Ver `AppPermission.defaultAssistantPermissions()` en código.

---

## Dueño vs ayudante

| Rol | Firestore `permissions` | Editable en app | Validación |
|-----|-------------------------|-----------------|------------|
| **Dueño** | Mapa completo, todos `true` tras bootstrap | No | Lee mapa en sesión (sincronizado en login) |
| **Ayudante** | Mapa personalizado o defaults legacy | Sí (por el dueño) | Lee mapa en sesión |

---

## Cobertura de enforcement (estado actual)

| Nivel | Descripción |
|-------|-------------|
| **UI condicional** | Accesos rápidos en `InventoryPage`, pestaña Compras, productos, panel Cuentas, banner caja |
| **Controllers** | `FinancialAccountsController`, `CashShiftController`, `ProductConfigureController` |
| **Middleware** | `dailyLendingMiddleware` (cobra diarios); varias rutas aún usan `ownerOnlyMiddleware` por rol |
| **Pendiente** | Gates completos en pestañas Inventario/Ventas, fiados, y sustituir `ownerOnlyMiddleware` por `PermissionMiddleware` donde aplique |

---

## Documentos relacionados

- [`ROLES_AND_PERMISSIONS.md`](ROLES_AND_PERMISSIONS.md) — resumen operativo
- [`firestore_rules_roles.md`](firestore_rules_roles.md) — reglas Firestore sugeridas (rol dueño/ayudante)
