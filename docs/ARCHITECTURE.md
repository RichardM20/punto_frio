# Arquitectura y normas de código — inventario productos

Normas **estables de ingeniería** para este repo (fuente única para criterios técnicos; [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) remite aquí y no las duplica). El **estado del producto, backlog y decisiones funcionales** viven en `PROJECT_CONTEXT.md`. La **guía de uso para el usuario del negocio** está en [`GUIA_USO_APP.txt`](GUIA_USO_APP.txt).

**Costo y precios al comprar:** promedio ponderado al registrar compra, disparadores B/C y recálculo opcional de `prices` por **producto** (`RegisterPurchaseParams.applyWeightedRetailPricesByProductId`, método **`applyWeightedRetailPricesFor`**) — comportamiento y UX en [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) (sección *Promedio ponderado*); lógica en `lib/data/models/inventory/weighted_average_pricing.dart` usando **`ProductModel.effectiveUnitsPerBox`** en costo unitario previo y al derivar caja; vista previa en `purchase_weighted_preview.dart`; integración en `PurchaseFirestoreService.registerPurchase`; resumen de compra en UI con **`RoundedDraggableSheetShell`** (`DetailSumaryCart`).

**Producto — caja configurable (`unitsPerBox`):** cada ítem en `products` puede definir cuántas unidades mínimas equivalen a una **caja** (Firestore `unitsPerBox`; legacy sin campo = 24). Afecta costo por unidad desde caja, desglose de stock en UI, líneas de venta/compra/fiado (`CartItemModel`, `CreateDebtLineInput`), sugerencias de precio/márgenes en formulario y promedio ponderado en compras. **Sixpack** sigue siendo **6** unidades en todo el dominio. El enum `UnitType.box` mantiene multiplicador **24** solo como etiqueta/legacy; donde existe `ProductModel`, usar **`unitsPerPresentation(box)`** / **`effectiveUnitsPerBox`**. Detalle funcional: [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) (*Inventario y producto*); guía de usuario: [`GUIA_USO_APP.txt`](GUIA_USO_APP.txt) (secciones 3.5 y 8.2). Tests: `test/weighted_average_pricing_test.dart` (p. ej. `uses custom unitsPerBox for prior unit cost`).

**Última revisión:** 15 de mayo de 2026.

**Flavors, apps Firebase por ID nativo y prefijo `pruebas_` en colecciones (solo flavor developer):** [`FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md).

---

## Stack

- **Flutter** 3.x, **GetX** (estado y navegación), **Firebase** Auth + Firestore.

---

## Capas y flujo de dependencias

```
Controller → Repository → Service → Firestore / Firebase
```

| Capa | Responsabilidad |
|------|-----------------|
| **Controllers** (`lib/modules/**/controllers/`) | Estado y orquestación de la UI (GetX). **No** importar ni usar `FirebaseFirestore` ni `collection()` / `doc()` directamente. |
| **Repositories** (`lib/data/repositories/`) | Casos de uso de lectura/escritura a nivel app; combinan servicios; mapean `Map<String, dynamic>` (con `id`) → modelos cuando el servicio no devuelve tipos de dominio. **Regla vigente:** organizar por subcarpeta de módulo (`auth/`, `inventory/`, `sales/`, `purchase/`, `financial/`, `debt/`, `supplier/`, `operational_expenses/`) y `general/` para piezas transversales cuando aplique. |
| **Services** (`lib/data/services/`) | Único lugar para paths de Firestore, transacciones, batches y llamadas a Firebase. Nombres: `*FirestoreService` o `*FirebaseService` según convención existente. **Regla vigente:** organizar por subcarpeta de módulo (`auth/`, `inventory/`, `sales/`, `purchase/`, `financial/`, `debt/`, `supplier/`, `operational_expenses/`) y `general/` para helpers transversales. |
| **Models** (`lib/data/models/`) | DTOs, `factory fromFirestore` / `fromMap` donde aplique; params de operación (`SaveSaleParams`, `RegisterPurchaseParams`, …). **Regla vigente:** organizar por subcarpeta de módulo (`auth/`, `inventory/`, `sales/`, `purchase/`, `financial/`, `debt/`, `supplier/`, `operational_expenses/`) y `general/` para piezas transversales. |

**Transacciones críticas** (stock + saldo + documento): encapsuladas en servicios, típicamente vía `FirebaseService.runTransaction`.

---

## Carpeta `lib/data/mappers/`

Utilidades de mapeo **`Map<String, dynamic>` → modelo** cuando conviene no repetir llamadas a `fromFirestore` / `fromMap` dentro de un `*FirestoreService` (p. ej. lecturas **dentro de transacciones**) y mantener el **mismo criterio** que usa el repositorio.

- **Sin I/O:** solo Dart; delegan en las fábricas del modelo (`ProductModel.fromFirestore`, etc.).
- **No sustituyen repositories:** los repos siguen orquestando casos de uso; el mapper es helper de la capa datos.
- **Barrel:** exportar desde `lib/data/data.dart` si forma parte del contrato reutilizable de datos.

**Ejemplo vigente:** `ProductFirestoreMapper.fromMap` → `ProductModel.fromFirestore` (usado en `PurchaseFirestoreService.registerPurchase` y `ProductRepository`).

---

## Regla de estructura en `lib/data/models/` (obligatoria)

Para mantener consistencia entre módulos, desde ahora el estándar es:

- Ubicar cada modelo en su subcarpeta de dominio dentro de `lib/data/models/`.
- Usar `lib/data/models/general/` solo para piezas compartidas por 2+ módulos (ej. utilidades de fecha Firestore, enums transversales, DTOs reutilizables).
- Mantener `lib/data/models/models.dart` como barrel único de salida para el resto de la app.
- Evitar crear modelos nuevos en la raíz de `lib/data/models/`; si aparece uno ahí, se considera pendiente de reubicación.

Subcarpetas objetivo vigentes:

- `auth/`
- `inventory/`
- `sales/`
- `purchase/`
- `financial/`
- `debt/`
- `supplier/`
- `operational_expenses/`
- `general/`

Checklist al agregar un modelo nuevo:

1. Crear archivo en la subcarpeta del módulo.
2. Actualizar export en `lib/data/models/models.dart`.
3. Si el modelo era compartido, justificar por qué vive en `general/`.
4. Ejecutar `flutter analyze` y **`flutter test`** antes de cerrar (los tests con `fake_cloud_firestore` cubren transacciones críticas).

---

## Carpeta `lib/core/`

Aquí va lo **compartido** entre módulos:

- **Rutas:** `core/routes/` (`app_pages.dart`, `Routes`).
- **Bindings:** `core/bindings.dart` (inyección GetX: `MainBindings`, `InventoryBinding`, …).
- **Widgets reutilizables** (snackbars, inputs compartidos, selectores transversales, hojas/modales transversales: p. ej. **`RoundedDraggableSheetShell`** / **`SheetDragHandle`** para bottom sheets con título fijo y cuerpo scroll — usado también en **`DetailSumaryCart`** (compra en curso), **`PurchaseDetailSheet`**, **`DetailSaleModal`**, fiados/proveedores/gastos; **`DocumentLineDetailCard`** / **`HistoryDetailSectionTitle`** para líneas de detalle en historial de venta/compra; **`CustomAlertDialog`** para diálogos de confirmación/alerts alineados al tema).
- **Búsqueda de producto:** **`ProductAutocompleteField`** (`lib/core/widgets/inputs/product_autocomplete_field.dart`) — autocomplete por nombre con catálogo (`products`) o `optionsBuilder` custom; utilidades **`productsForAutocompleteOptions`** y **`foldSpanishSearch`** en `lib/core/utils/products/` (export `utils.dart`).
- **Extensiones** (p. ej. moneda `.toCOP` en `core/extensions/`).
- **Errores:** `AppFailure`, `FailureMapper`, presentación vía snackbars.
- **Servicios de app** no-Firestore: logger, layout, utilidades de UI (`LayoutService`, etc.).
- **Autorización (RBAC):** `lib/core/auth/` — `AppRole`, `RoleCapabilities`, `AuthorizationService`; sesión con rol en `UserSessionStorageService`; middleware `RoleMiddleware` en rutas GetX. Perfil Firestore: `users/{uid}` vía `UserFirestoreService` / `UserProfileRepository`. Matriz y despliegue de reglas: [`firestore_rules_roles.md`](firestore_rules_roles.md).
- **Tenant de negocio (dueño / ayudante):** `UserSessionStorageService.userId` = uid de Auth (login, middleware). `businessUserId` = tenant para Firestore: dueño → su `userId`; ayudante → `owner_user_id` del perfil (`users/{assistantUid}`). Repositorios inyectan **`businessUserId`** en queries y escrituras (`user_id` en documentos = dueño). `user_name` en ventas/fiados = nombre de quien opera (ayudante o dueño). Alta ayudante: `createAssistantProfile(ownerUserId: uid del dueño logueado)`.

**UI responsive (móvil + web):** toda pantalla nueva debe usar ancho disponible con `LayoutBuilder`/`MediaQuery`, acotar columnas anchas con `LayoutService.maxContentWidth`, y en formularios en vista ancha limitar la columna con `LayoutService.formColumnMaxWidth` y padding horizontal según ancho (ver `LayoutService.financialAccountsLayoutForWidth`). Detalle y checklist en `.cursor/rules/ui-custom-widgets-reuse.mdc` (sección *Responsive móvil y web*).

Si un widget es **específico de un módulo**, vive en `lib/modules/<módulo>/widgets/`, no en `core/`.

### Regla de estructura en `lib/core/widgets/` y `lib/core/utils/` (obligatoria)

- `core/widgets/` se organiza por **categorías de UI reutilizable** (no por módulo), por ejemplo: `cards/`, `inputs/`, `sheets/`, `dialogs/`, `buttons/`, `feedback/`, `indicators/`, `layout/`, `filters/`, `text/`.
- `core/utils/` se organiza por **tipo de utilidad transversal** (no por módulo), por ejemplo: `app/` (`theme_utils.dart`: **`quickActionChipShape`** para `ActionChip`), `formatters/`, `pickers/`, `platform/`, `periods/` (**`supplier_period_range_utils.dart`**: **`supplierRangeForFilter`** `[startInclusive, endExclusive)` por `PeriodFilter` + ancla; **`initialDayRange`** para primer carga día), `products/`.
- Mantener los barrels `lib/core/widgets/widgets.dart` y `lib/core/utils/utils.dart` como punto de entrada estable para imports reutilizables.
- Al crear una pieza nueva en `core/`, ubicarla por categoría funcional; si resulta específica de un módulo, moverla a `lib/modules/<modulo>/widgets/` o utilitario del módulo.

**Tema, colores y estilos de texto (centralizado en `lib/core/theme/`)**

| Archivo | Clase | Rol |
|---------|-------|-----|
| `app_design_colors.dart` | `AppDesignColors` | Fuente única de colores: marca (primary, secondary), semánticos (error, warning, success + surfaces/snackbars), neutrales (`onSurface`, `onSurfaceStrong`, `onSurfaceMuted`, `onSurfaceVariant`, `hint`, `borderSubtle`, `divider`, `borderChip`), variación frío/clima, y snackbars. **Prohibido** `Colors.grey.*`, `Colors.white`, `Colors.indigo`, `Colors.blue`, `Color(0xFF...)` de marca o `theme.colorScheme` para colores; si falta un token, agregarlo aquí. |
| `app_deding_text_styles.dart` | `AppDesignTextStyles` | Estilos Inter (regular/semibold/bold/extraBold 9–26) y Manrope display (18–32). Cada método acepta `Color?` override. **No** `TextStyle(...)` locales ni `.copyWith(fontSize: …)` si existe el token del tamaño. |
| `app_theme.dart` | `AppTheme` | `ThemeData` centralizado (`AppTheme.light`) construido exclusivamente con `AppDesignColors` y `AppDesignTextStyles`. Se consume en `main.dart` como `theme: AppTheme.light`. **No** editar `ThemeData` inline en `main.dart`. |

**Mapeo gris Material → token**

| Material | Token |
|----------|-------|
| `Colors.grey.shade500` | `AppDesignColors.hint` |
| `Colors.grey.shade600` | `AppDesignColors.onSurfaceVariant` |
| `Colors.grey.shade700` | `AppDesignColors.onSurfaceMuted` |
| `Colors.grey.shade800` | `AppDesignColors.onSurfaceStrong` |
| `Colors.white` (superficie) | `AppDesignColors.surface` |
| `Colors.white` (sobre primary/error) | `AppDesignColors.onPrimary` / `onError` |
| `Colors.black12` (borde chip) | `AppDesignColors.borderChip` |

**Auditoría local:** `./tool/audit_theme.sh` (falla si hay `TextStyle(`, `Colors.grey|white|…` o `Color(0x` fuera de `lib/core/theme/`).

- **Chips de acción rápida:** `chipTheme.shape` usa `quickActionChipShape` de `lib/core/utils/app/theme_utils.dart` (borde `AppDesignColors.borderChip`, radio 8).
- **Excepción permitida:** `Colors.transparent` en sheets/modales; `Colors.black.withValues(alpha: …)` solo para sombras/elevación local.

---

## Helpers transaccionales (cuentas y documento de venta)

Para no duplicar validación de `financial_accounts` ni el shape de `sales` entre ventas, compras y **fiados**:

| Pieza | Ubicación | Rol |
|-------|-----------|-----|
| Cuenta en transacción | `lib/data/services/financial/financial_account_transaction_helpers.dart` | Lectura/validación de cuenta activa y pertenencia; `increment`/`decrement` de `current_balance` + `updated_at` dentro de una `Transaction`. |
| Escritura venta en transacción | `lib/data/services/general/sale_firestore_transaction_writes.dart` | Cabecera `sales`, subcolecciones `payment_splits` y `details`; flag **`deductStockFromProducts`** para omitir descuento de stock cuando el inventario ya salió (p. ej. fiado). Campo **`date`**: `Timestamp` si **`SaveSaleParams.saleRecordedAt`** viene informado (p. ej. liquidación de fiado = fecha de creación de la deuda); si no, `FieldValue.serverTimestamp()`. |
| Venta solo registro contable | `SalesFirestoreService.recordSaleLedgerOnly` | Misma validación de ítems y tramos que `saveSale`, pero **sin** mutar `stockUnits` ni cuentas (dinero ya ingresó por abonos del fiado). |

Los servicios de dominio (`SalesFirestoreService`, `PurchaseFirestoreService`, `DebtFirestoreService`) siguen siendo quienes abren `runTransaction` y ordenan lecturas/escrituras según reglas de Firestore.

---

## Módulo `debts/` (fiados)

- **Rutas:** `Routes.DEBT_CREATE`, `Routes.DEBT_DETAIL` / `Routes.debtDetailPath(id)`, **`Routes.DEBTOR_DEBTS`** / **`Routes.debtorDebtsPath(debtorId)`** en `app_pages.dart`; middleware de auth.
- **Bindings:** `CreateDebtBinding`, `DebtDetailBinding`, **`DebtorDebtsBinding`**; dependencias en `lib/core/bindings.dart` (`DebtRepository`, `DebtFirestoreService`, etc.).
- **Capas:** `DebtsController`, `CreateDebtController`, `DebtDetailController` → `DebtRepository` → `DebtFirestoreService` (sin Firebase en controllers).
- **Entrada UX:** desde **Inventario**, **Deudores** → `DebtsPage` (agrupado por deudor, solo con saldo); detalle por deudor → `DebtorDebtsPage`; alta con `Routes.DEBT_CREATE`.
- **Widgets del módulo:** `lib/modules/debts/widgets/` (listado agrupado, formulario, líneas con **`ProductAutocompleteField`**, detalle en `debt_detail/`). Core: `ProductAutocompleteField`, `productsForAutocompleteOptions`, `foldSpanishSearch`.
- **Confirmación en alta de deuda:** `CreateDebtSummaryBar` + `CustomAlertDialog` antes de `submitDebt`.
- **Detalle:** preview acotada + hojas «Ver todo» / «Ver más»; sin ampliar líneas desde detalle en UI actual.
- **Detalle funcional:** [`MODULE_DEBTS.md`](MODULE_DEBTS.md).

---

## Módulo `sales/` — pantalla inline y alta de línea (`AddSaleLineSheet`)

- **Pantalla:** `SalesPage` — **`SalesProductLookupField`** con **`SalesProductSearchDropfield`** (`RawAutocomplete`, panel flotante; solo ventas; **`displayStringForOption` vacío** y **`SalesController.resetProductSearch()`** al elegir producto) + escáner móvil (`BarcodeScannerSheet`, **`findPresentationByBarcode`**); carrito **`SalesCartSection`**, checkout **`SalesCheckoutSection`**, pie **`SalesConfirmBar`**. **`ListProducts`** queda como widget legacy, fuera del flujo principal.
- **Animaciones:** `SalesCartItemEntrance` (entrada escalonada por índice), `AnimatedSwitcher` estado vacío ↔ carrito, `SalesConfirmBarEntrance`; util `sales_cart_line_key.dart`.
- **Sheet:** **`openAddSaleLineSheet`** / **`AddSaleLineSheet`** en `lib/modules/sales/widgets/add_sale_line_sheet.dart` (`Get.bottomSheet`, dos pasos): temperatura → presentación → **`SalesController.addToCart`**.
- **Historial:** filtros tipo cuenta y ayudante en **`CustomFiltersSheet`**; `sales_history_report_filters.dart`; tests `sales_history_report_filters_test.dart`, `presentation_barcode_lookup_test.dart`.
- **Doc:** [`MODULE_SALES_INLINE.md`](MODULE_SALES_INLINE.md).
- **Implementación sheet:** layout propio (cabecera **X** en paso 2); **`SheetDragHandle`**; no **`RoundedDraggableSheetShell`** (pasos variables).
- **Dominio:** **`Temperature.ambient`** persiste igual; clave de precios **`Caliente`**; etiqueta UI «Al clima».

---

## Módulo `operational_expenses/` (proveedores y gastos)

- **Rutas proveedores:** `Routes.SUPPLIERS`, `Routes.SUPPLIER_CREATE`, `Routes.SUPPLIER_DETAIL` / `Routes.supplierDetailPath(id)`.
- **Rutas gastos:** `Routes.OPERATIONAL_EXPENSES`; alta como bottom sheet (`openRegisterOperationalExpenseSheet`).
- **Bindings:** `SuppliersBinding`, `CreateSupplierBinding`, `SupplierDetailBinding`, `OperationalExpensesBinding`, `RegisterOperationalExpenseBinding` en `lib/core/bindings.dart` — `_ensureSupplierDependencies()` registra `OperationalExpenseFirestoreService` + `OperationalExpenseRepository`; **detalle proveedor** (pago y deuda), **alta gasto** llaman además `_ensureFinancialDependenciesForBalanceTransfer()` para `FinancialAccountsController` / selector de cuenta.
- **Capas:** `SuppliersController`, `CreateSupplierController`, `SupplierDetailController`, `OperationalExpensesListController`, `RegisterOperationalExpenseController` → `OperationalExpenseRepository` → `OperationalExpenseFirestoreService` (sin Firebase en controllers).
- **Datos proveedores:** `suppliers` (ficha contacto + `outstanding_debt_cop`) y subcolección `balance_movements` con **`payment`** o **`new_debt`** (monto, nota, fecha; cuenta solo en pago); **`new_debt`** no debita cuentas; **`payment`** sí, en la misma transacción, y reduce `outstanding_debt_cop` hasta 0. Constantes `collectionNameSuppliers`, `collectionNameSupplierBalanceMovements`.
- **Datos gastos:** colección `operational_expenses` (`collectionNameOperationalExpenses`); registro con débito en cuenta en la misma transacción.
- **Entrada UX:** **Inventario** → `InventoryQuickActionsSection` → **Proveedores** / **Gastos** (misma familia visual que deudores donde aplica).
- **Widgets:** selector de periodo reusable en `lib/core/widgets/filters/period_selector.dart` (`PeriodSelector`); `lib/modules/operational_expenses/widgets/` — listado, hero detalle, movimientos, `RegisterSupplierMovementSheet`, **`register_operational_expense_sheet.dart`** (`openRegisterOperationalExpenseSheet`, bottom sheet con `RoundedDraggableSheetShell`; sin ruta pantalla completa).
- **Tests:** `test/supplier_payment_debits_account_fake_firestore_test.dart`, `test/operational_expense_register_fake_firestore_test.dart`, `test/create_supplier_controller_test.dart`.

### Patrón estándar: `PeriodSelector` + `changePeriod(...)`

Para filtros por **Día/Semana/Mes** en módulos nuevos, usar el mismo patrón implementado en detalle de proveedor:

1. **Page (UI):** renderizar `PeriodSelector` y delegar eventos al controller.
   - `onPeriodChanged: controller.changePeriod`
   - `onDaySelected`: forzar periodo día y enviar rango puntual `DateTimeRange(start: day, end: day)`
2. **Controller:** exponer método `changePeriod(PeriodFilter value, DateTimeRange range)` y usar ese `range` para recargar datos.
3. **Regla de datos:** consultas por rango siempre usan `[startInclusive, endExclusive)` en repositorio/servicio.
4. **Navegación temporal:** `PeriodSelector` limita avance al periodo actual (no futuro) y permite retroceder.
5. **Carga UX:** durante `changePeriod`, marcar bandera reactiva (`isLoading...`) para spinner en lista.

Ejemplo de firma recomendada en controller:

`Future<void> changePeriod(PeriodFilter value, DateTimeRange range)`

Y en la página:

`onPeriodChanged: controller.changePeriod`

`onDaySelected: (day) => controller.changePeriod(PeriodFilter.day, DateTimeRange(start: day, end: day))`

Estado funcional y reglas de negocio históricas frente al roadmap: [`ROADMAP_OPERATIONAL_EXPENSES.md`](ROADMAP_OPERATIONAL_EXPENSES.md).

### Historial comercial (`sales` / `purchases`): `PeriodSelector` + rango en Firestore

Las pantallas **Historial de ventas** (`HistoryPage`, módulo `sales/`) e **Historial de compras** (`PurchaseHistoryPage`, módulo `purchase/`) reutilizan el mismo widget **`PeriodSelector`** (`lib/core/widgets/filters/period_selector.dart`). El callback **`onPeriodChanged`** recibe un **`DateTimeRange`** cuyo **`end`** es **exclusivo** (medianoche del día siguiente al último día del periodo), alineado con **`initialDayRange()`** (`lib/core/utils/periods/supplier_period_range_utils.dart`).

| Pieza | Ubicación | Rol |
|-------|-----------|-----|
| UI periodo + total | `HistoryDailySummaryBanner`, `SummaryBanner` | `PeriodSelector` + total COP del listado cargado (suma de `total_final` / `total_cost` según módulo). |
| Controllers | `HistoryController`, `PurchaseHistoryController` | **`selectedRange`** (`Rx<DateTimeRange>`); **`loadSalesForRange`** / **`loadPurchasesForRange`** (y wrappers **`loadSalesForDay`** / **`loadPurchasesForDay`** si se necesita un día calendario explícito). |
| Repositorio | `SalesRepository.getSales`, `PurchaseRepository.getPurchases` | Parámetros **`startInclusive`**, **`endExclusive`**; inyectan **`businessUserId`** de sesión hacia el servicio. |
| Servicio | `SalesFirestoreService.getSales`, `PurchaseFirestoreService.getPurchases` | Query: `user_id`, `date` ∈ **[startInclusive, endExclusive)**, `orderBy('date', descending: true)`. |

**Índices Firestore:** al combinar `where` en `date` con `orderBy`, la consola puede pedir un índice compuesto (`user_id` + `date`).

---

## Módulos `balance_transfer/` e `account_balance_credit/` (cuentas financieras)

Ambos comparten **`FinancialRepository`** / **`FinancialFirestoreService`**, bindings que llaman a **`_ensureFinancialDependenciesForBalanceTransfer`** (`FinancialAccountsController` + `FinancialRepository`), y acceso desde **`FinancialAccountsSection`** en Inventario/Productos.

### `balance_transfer/`

- **Propósito:** reubicar saldo entre dos cuentas activas **sin** crear dinero nuevo; el total «suma de cuentas» no cambia.
- **Rutas:** `Routes.BALANCE_TRANSFER`, `Routes.BALANCE_TRANSFER_HISTORY`; bindings `BalanceTransferBinding`, `BalanceTransferHistoryBinding`.
- **Persistencia:** colección **`balance_transfers`** (transacción con `increment`/`decrement` en cuentas). Reglas sugeridas: [`firestore_rules_balance_transfers.md`](firestore_rules_balance_transfers.md).

### `account_balance_credit/`

- **Propósito:** registrar **ingreso de saldo** (retiro bancario a caja, aporte, corrección) acreditando una cuenta activa; **nota obligatoria** para auditoría.
- **Rutas:** `Routes.ACCOUNT_BALANCE_CREDIT`, `Routes.ACCOUNT_BALANCE_CREDIT_HISTORY`; bindings `AccountBalanceCreditBinding`, `AccountBalanceCreditHistoryBinding`. Los controllers del módulo se eliminan en **`InventoryBinding.clearUserSessionDependencies`** junto al resto de finanzas.
- **Persistencia:** colección **`account_balance_credits`** en la misma transacción que **`FinancialAccountTransactionHelpers.incrementAccountBalance`**. Modelos: **`CreditAccountBalanceParams`**, **`AccountBalanceCreditRecord`**. Reglas sugeridas: [`firestore_rules_account_balance_credits.md`](firestore_rules_account_balance_credits.md).
- **Tests:** transacción cubierta en **`test/account_balance_credit_fake_firestore_test.dart`** (`fake_cloud_firestore`).

---

## Convenciones de nombre

- Servicios Firestore: `*FirestoreService`.
- Repositorios: `*Repository`.
- Controladores: `*Controller`.
- **Acceso GetX en controllers:** cada `*Controller` expone `static XController get to => Get.find<XController>();` (o con `tag` si el binding es efímero, p. ej. wizard de cierre). En UI: **`GetView<T>`** (`controller`) o **`T.to`** en sheets/actions/StatefulWidget; no usar `Get.find<FooController>()` fuera del getter `to`.
- Modelos: `*Model`.
- Nombres de colección centralizados en `firebase_service.dart` (getters); prefijo `pruebas_` solo en entorno **developer** — [`FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md).
- Rutas: `Routes.*` en `app_pages.dart`.
- Montos en UI: extensión **`.toCOP`** (`CurrencyExtension`).

---

## Límites orientativos por archivo `.dart`

Son **guías** para mantener revisiones y refactors simples; no bloquean merges por sí solas.

| Tipo de archivo | Orientación |
|-----------------|-------------|
| Pantallas / controllers | Si supera **~300 líneas**, valorar extraer widgets privados, métodos a extensiones o archivos `*_state.dart` / widgets en `widgets/`. |
| Servicios con transacciones largas | Hasta **~400 líneas** es aceptable; por encima, extraer helpers privados o clases internas en el mismo archivo, o dividir por responsabilidad (lectura vs escritura) si queda claro. |
| Widgets de formulario / matrices | **~150–200 líneas** por widget; si crece, sub-widgets en archivos dedicados en el mismo módulo. |

Si un archivo **crece de forma sostenida** por encima de **~350–400 líneas**, priorizar partirlo en el **mismo módulo** antes de mezclar responsabilidades entre capas.

---

## Nuevo módulo o funcionalidad (checklist)

1. **Carpeta** bajo `lib/modules/<nombre>/`:
   - `pages/` — pantallas.
   - `widgets/` — UI del módulo.
   - `controllers/` — GetX controllers.
   - Barrel `lib/modules/<nombre>/<nombre>.dart` exportando lo público del módulo.
2. **Rutas:** registrar en `lib/core/routes/app_pages.dart` y constantes en `Routes`.
3. **Bindings:** registrar dependencias en `lib/core/bindings.dart` (o binding dedicado enlazado desde el padre).
4. **Datos:** si hay Firestore nuevo, añadir servicio en su **subcarpeta de módulo** dentro de `lib/data/services/`, repositorio en su **subcarpeta de módulo** dentro de `lib/data/repositories/`, y modelos en su **subcarpeta de módulo** dentro de `lib/data/models/`; usar `general/` solo para piezas transversales. Los mappers compartidos Map→modelo van en `lib/data/mappers/` solo si evitan duplicar fábricas en servicios transaccionales o alinean criterio con el repo; **sin** Firebase en controllers.
5. **Core solo si es transversal:** widget o util usado desde **varios** módulos → `lib/core/widgets/` o `lib/core/utils/`.
6. **Documentación:** actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) si cambia alcance del producto o del backlog; añadir `///` en métodos públicos de services, repositories, models y controllers nuevos o tocados (especialmente stock y saldos).
7. **UI móvil + web:** cumplir responsive según `LayoutService` y la regla *Responsive móvil y web* en `.cursor/rules/ui-custom-widgets-reuse.mdc` (probar anchos estrecho/medio/ancho).

---

## Cierre de módulo (checklist obligatorio)

Cuando se considera **terminado** un módulo o una funcionalidad vertical (MVP listo para integrar o entregar), ejecutar este cierre antes del merge o del tag:

1. **Tests:** `flutter test` en verde en la raíz del paquete.
   - **Modelos / lógica pura:** tests unitarios (`fromMap`, validaciones, cálculos) en `test/`.
   - **Widgets del módulo:** al menos pruebas de humo o de regresión sobre pantallas/widgets críticos (montos con `.toCOP`, campos obligatorios, estados vacíos). No montar `MyApp` completo si exige Firebase/Auth en GetX sin dobles: preferir `MaterialApp` + widget bajo prueba o inyección de fakes.
   - **Servicios Firestore con transacciones:** donde aplique, tests con **`fake_cloud_firestore`** inyectando `FirebaseService` con `FirebaseFirestore` falso (ver `test/financial_transfer_balance_fake_firestore_test.dart`, `test/account_balance_credit_fake_firestore_test.dart`), o mocks del repositorio si el contrato es suficiente.
2. **Documentación de producto:** si cambió alcance, backlog o estado implementado, actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md).
3. **Firestore:** si hay colecciones o reglas nuevas o cambiadas, actualizar el documento de reglas correspondiente en `docs/` (p. ej. `docs/firestore_rules_*.md`) y dejar reflejados índices compuestos necesarios.
4. **Roadmaps / diseño:** si la feature tenía guía en `docs/` (p. ej. `ROADMAP_*.md`), al cerrar el MVP actualizar **`PROJECT_CONTEXT.md`** (y conservar o sustituir el roadmap según acuerdo del equipo). Roadmaps ya cumplidos pueden retirarse de `docs/` si el estado quedó reflejado en contexto y arquitectura.
5. **Revisión de capas:** rutas, bindings, barrel del módulo y ausencia de Firebase en controllers (releer checklist *Nuevo módulo* arriba).
6. **Novedades de versión (usuario):** si la feature es visible para el negocio, añadir bullet en [`lib/core/release_notes/app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart) para la versión en curso; ver [`RELEASE_NOTES.md`](RELEASE_NOTES.md) y [`MODULE_RELEASE_NOTES.md`](MODULE_RELEASE_NOTES.md). Si la versión+build ya se publicó, subir build (o patch al release) para que el modal vuelva a mostrarse una vez.

### Módulo `week_summary` («Semana a semana», MVP hasta Semana 5)

Cierre MVP incluye **KPIs por periodo**, **disposición mensual** (Recaudar / Reinvertir + historiales) y documentación en [**`docs/MODULE_WEEK_SUMMARY.md`**](MODULE_WEEK_SUMMARY.md).

| Criterio | Estado |
|----------|--------|
| Doc módulo | [`MODULE_WEEK_SUMMARY.md`](MODULE_WEEK_SUMMARY.md) — rutas, UI, Firestore, capas, tests, evolutivos. |
| Tests | `test/week_summary_math_and_composer_test.dart` + `test/owner_profit_disposition_fake_firestore_test.dart`. |
| `PROJECT_CONTEXT.md` | Sección implementada `week_summary` + tabla plan técnico. |
| Firestore | Colecciones `owner_profit_withdrawals`, `owner_profit_reinvest_decisions`; reglas e índices en [`firestore_rules_owner_profit_disposition.md`](firestore_rules_owner_profit_disposition.md) (**desplegar** según entorno; índice compuesto si la consola lo exige). |
| Roadmap diseño | [`docs/sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md`](sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md). |
| Guía usuario | [`docs/GUIA_USO_APP.txt`](GUIA_USO_APP.txt) § 3.4.1. |
| Capas | `WeekSummaryController` → `WeekSummaryRepository` + `WeekSummaryComposer` / `week_summary_math`; `FinancialRepository` → `FinancialFirestoreService`; sin Firebase en controllers. |

### Módulo `cash_shift` («Cierre de caja», MVP)

Cierre MVP incluye **turno diario**, **caja mayor/menor**, **conciliación bancaria**, **Reporte Z**, **reglas de calendario** y documentación en [**`docs/MODULE_CASH_SHIFT.md`**](MODULE_CASH_SHIFT.md).

| Criterio | Estado |
|----------|--------|
| Doc módulo | [`MODULE_CASH_SHIFT.md`](MODULE_CASH_SHIFT.md) — rutas, UI, Firestore, capas, tests, evolutivos. |
| Organización UI | `actions/` (flujos, PDF, preview); `widgets/` por subflujo — [`.cursor/rules/module-widgets-subfolders.mdc`](../.cursor/rules/module-widgets-subfolders.mdc). |
| Tests | `test/cash_shift_fake_firestore_test.dart`, `test/cash_shift_calendar_rules_test.dart`, `test/cash_shift_account_routing_test.dart`, `test/cash_shift_report_pdf_test.dart`, `test/cash_close_reminder_test.dart`, `test/cash_shift_closed_mobile_widget_test.dart` y utilidades asociadas. |
| `PROJECT_CONTEXT.md` | Sección `cash_shifts` + implementado `cash_shift/`. |
| Firestore | Colección `cash_shifts`; reglas e índices en [`firestore_rules_cash_shifts.md`](firestore_rules_cash_shifts.md) (**desplegar** según entorno). |
| Guía usuario | [`docs/GUIA_USO_APP.txt`](GUIA_USO_APP.txt) § 3.3.4; ayuda in-app `cash_shift`. |
| Capas | `CashShiftController` → `CashShiftRepository` → `CashShiftFirestoreService` + `CashShiftLedgerService`; sin Firebase en controllers. |

---

## Publicación APK y web (versión y despliegue)

Cuando el código estable viva en la rama acordada (p. ej. **`developer`**) y se quiera **subir build** a usuarios:

0. **Completar notas de novedades** para la versión que se generará: entrada en [`lib/core/release_notes/app_release_notes.dart`](../lib/core/release_notes/app_release_notes.dart) con la clave **`X.Y.Z+build` post-incremento** (checklist en [`RELEASE_NOTES.md`](RELEASE_NOTES.md)).
1. Desde la raíz del repo ejecutar: **`bash scripts/release_apk_and_web.sh`**.
2. El script **incrementa** la línea **`version:`** en [`pubspec.yaml`](../pubspec.yaml): sube el **patch** semántico (`major.minor.patch`) y el **build number** tras `+` (p. ej. `1.0.2+3` → `1.0.3+4`).
3. A continuación ejecuta `flutter pub get`, build **release** con **prod** y **`--dart-define=APP_FLAVOR=prod`** (ver [`scripts/release_apk_and_web.sh`](../scripts/release_apk_and_web.sh)) y **`firebase deploy --only hosting`**.
4. **Commitear** el cambio de `pubspec.yaml` (y `pubspec.lock` si aplica) **después** del script si se versiona ese release en el historial de Git, o seguir el flujo interno del equipo (tag, PR solo de versión, etc.).

**Android con flavors:** el proyecto define `prod` y `developer`. El script de release usa **`flutter build apk --release --flavor prod --dart-define=APP_FLAVOR=prod`** (ver [`FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md)).

**CI (GitHub Actions):** en **`main`**, además del APK a App Distribution, el workflow [`.github/workflows/firebase-hosting-web.yml`](../.github/workflows/firebase-hosting-web.yml) construye **web** y ejecuta **`firebase deploy --only hosting`** (mismo `APP_FLAVOR=prod` que el script local). Secretos y rol **Firebase Hosting Admin** en la cuenta de servicio: [`FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md) (*CI: push a `main` → Web → Firebase Hosting*).

No mezclar en el mismo paso la integración de features y el bump de versión si el equipo prefiere PR de código primero y **release** como paso explícito posterior.

---

## Documentación en código (`///`)

- Métodos **públicos** de `services`, `repositories`, `models` y `controllers`: documentar con `///`.
- En operaciones de **stock** (deducción, ingreso, validación) y **transacciones** con cuentas: describir efectos en Firestore y orden lógico cuando no sea obvio.

---

## Errores y UI

- Errores de dominio/red: **`AppFailure`**; mapeo a mensajes: **`FailureMapper`**; feedback en pantalla con los snackbars/helpers de `core/widgets/`.
- Estandarizar `try/catch` + mapeo en servicios según backlog en `PROJECT_CONTEXT.md`.

---

## Resumen rápido

1. Firebase solo en **services**.  
2. **Repositories** orquestan y tipan.  
3. **Controllers** solo UI/estado GetX.  
4. **`.toCOP`** en montos visibles; modelos con **`fromFirestore`** / **`fromMap`** según capa.  
5. **Core** = compartido; **modules** = acoplamiento por feature.  
6. Archivos largos: partir por **widgets** o **helpers** en el mismo módulo, respetando capas.  
7. **`lib/data/mappers/`:** Map→modelo sin Firebase; usar cuando servicio y repo deben compartir el mismo mapeo.
