# Arquitectura y normas de código — inventario productos

Normas **estables de ingeniería** para este repo (fuente única para criterios técnicos; [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) remite aquí y no las duplica). El **estado del producto, backlog y decisiones funcionales** viven en `PROJECT_CONTEXT.md`.

**Costo y precios al comprar:** promedio ponderado al registrar compra, disparadores B/C y recálculo opcional de `prices` — comportamiento y UX descritos en [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) (sección *Promedio ponderado*); lógica en `lib/data/models/weighted_average_pricing.dart`, integración en `PurchaseFirestoreService.registerPurchase`.

**Última revisión:** 3 de mayo de 2026.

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
| **Repositories** (`lib/data/repositories/`) | Casos de uso de lectura/escritura a nivel app; combinan servicios; mapean `Map<String, dynamic>` (con `id`) → modelos cuando el servicio no devuelve tipos de dominio. |
| **Services** (`lib/data/services/`) | Único lugar para paths de Firestore, transacciones, batches y llamadas a Firebase. Nombres: `*FirestoreService` o `*FirebaseService` según convención existente. |
| **Models** (`lib/data/models/`) | DTOs, `factory fromFirestore` / `fromMap` donde aplique; params de operación (`SaveSaleParams`, `RegisterPurchaseParams`, …). |

**Transacciones críticas** (stock + saldo + documento): encapsuladas en servicios, típicamente vía `FirebaseService.runTransaction`.

---

## Carpeta `lib/data/mappers/`

Utilidades de mapeo **`Map<String, dynamic>` → modelo** cuando conviene no repetir llamadas a `fromFirestore` / `fromMap` dentro de un `*FirestoreService` (p. ej. lecturas **dentro de transacciones**) y mantener el **mismo criterio** que usa el repositorio.

- **Sin I/O:** solo Dart; delegan en las fábricas del modelo (`ProductModel.fromFirestore`, etc.).
- **No sustituyen repositories:** los repos siguen orquestando casos de uso; el mapper es helper de la capa datos.
- **Barrel:** exportar desde `lib/data/data.dart` si forma parte del contrato reutilizable de datos.

**Ejemplo vigente:** `ProductFirestoreMapper.fromMap` → `ProductModel.fromFirestore` (usado en `PurchaseFirestoreService.registerPurchase` y `ProductRepository`).

---

## Carpeta `lib/core/`

Aquí va lo **compartido** entre módulos:

- **Rutas:** `core/routes/` (`app_pages.dart`, `Routes`).
- **Bindings:** `core/bindings.dart` (inyección GetX: `MainBindings`, `InventoryBinding`, …).
- **Widgets reutilizables** (snackbars, inputs compartidos, selectores transversales, hojas/modales transversales: p. ej. **`RoundedDraggableSheetShell`** / **`SheetDragHandle`** para bottom sheets con título fijo y cuerpo scroll; **`DocumentLineDetailCard`** / **`HistoryDetailSectionTitle`** para líneas de detalle en historial de venta/compra; **`CustomAlertDialog`** para diálogos de confirmación/alerts alineados al tema).
- **Búsqueda de producto:** **`ProductAutocompleteField`** (`product_autocomplete_field.dart`) — autocomplete por nombre con catálogo (`products`) o `optionsBuilder` custom; utilidades **`productsForAutocompleteOptions`** y **`foldSpanishSearch`** en `core/utils/` (export `utils.dart`).
- **Extensiones** (p. ej. moneda `.toCOP` en `core/extensions/`).
- **Errores:** `AppFailure`, `FailureMapper`, presentación vía snackbars.
- **Servicios de app** no-Firestore: logger, layout, utilidades de UI (`LayoutService`, etc.).

**UI responsive (móvil + web):** toda pantalla nueva debe usar ancho disponible con `LayoutBuilder`/`MediaQuery`, acotar columnas anchas con `LayoutService.maxContentWidth`, y en formularios en vista ancha limitar la columna con `LayoutService.formColumnMaxWidth` y padding horizontal según ancho (ver `LayoutService.financialAccountsLayoutForWidth`). Detalle y checklist en `.cursor/rules/ui-custom-widgets-reuse.mdc` (sección *Responsive móvil y web*).

Si un widget es **específico de un módulo**, vive en `lib/modules/<módulo>/widgets/`, no en `core/`.

---

## Helpers transaccionales (cuentas y documento de venta)

Para no duplicar validación de `financial_accounts` ni el shape de `sales` entre ventas, compras y **fiados**:

| Pieza | Ubicación | Rol |
|-------|-----------|-----|
| Cuenta en transacción | `lib/data/services/financial_account_transaction_helpers.dart` | Lectura/validación de cuenta activa y pertenencia; `increment`/`decrement` de `current_balance` + `updated_at` dentro de una `Transaction`. |
| Escritura venta en transacción | `lib/data/services/sale_firestore_transaction_writes.dart` | Cabecera `sales`, subcolecciones `payment_splits` y `details`; flag **`deductStockFromProducts`** para omitir descuento de stock cuando el inventario ya salió (p. ej. fiado). Campo **`date`**: `Timestamp` si **`SaveSaleParams.saleRecordedAt`** viene informado (p. ej. liquidación de fiado = fecha de creación de la deuda); si no, `FieldValue.serverTimestamp()`. |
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

## Módulo `operational_expenses/` (proveedores y gastos)

- **Rutas proveedores:** `Routes.SUPPLIERS`, `Routes.SUPPLIER_CREATE`, `Routes.SUPPLIER_DETAIL` / `Routes.supplierDetailPath(id)`.
- **Rutas gastos:** `Routes.OPERATIONAL_EXPENSES`, `Routes.OPERATIONAL_EXPENSE_REGISTER`.
- **Bindings:** `SuppliersBinding`, `CreateSupplierBinding`, `SupplierDetailBinding`, `OperationalExpensesBinding`, `RegisterOperationalExpenseBinding` en `lib/core/bindings.dart` — `_ensureSupplierDependencies()` registra `OperationalExpenseFirestoreService` + `OperationalExpenseRepository`; **detalle proveedor**, **registro de pago** y **alta gasto** llaman además `_ensureFinancialDependenciesForBalanceTransfer()` para `FinancialAccountsController` / selector de cuenta.
- **Capas:** `SuppliersController`, `CreateSupplierController`, `SupplierDetailController`, `OperationalExpensesListController`, `RegisterOperationalExpenseController` → `OperationalExpenseRepository` → `OperationalExpenseFirestoreService` (sin Firebase en controllers).
- **Datos proveedores:** `suppliers` (ficha contacto; sin saldo pendiente en el documento) y subcolección `balance_movements` solo escrituras **`payment`** (monto, nota, cuenta, fecha); débito atómico en `financial_accounts`. Constantes `collectionNameSuppliers`, `collectionNameSupplierBalanceMovements`.
- **Datos gastos:** colección `operational_expenses` (`collectionNameOperationalExpenses`); registro con débito en cuenta en la misma transacción.
- **Entrada UX:** **Inventario** → `InventoryQuickActionsSection` → **Proveedores** / **Gastos** (misma familia visual que deudores donde aplica).
- **Widgets:** `lib/modules/operational_expenses/widgets/` — listado, hero detalle, `SupplierPeriodFilterRow` (chips alineados a `DebtorDebtsPage`), movimientos, `RegisterSupplierMovementSheet`, formulario gasto, etc.
- **Tests:** `test/supplier_payment_debits_account_fake_firestore_test.dart`, `test/operational_expense_register_fake_firestore_test.dart`, `test/create_supplier_controller_test.dart`.

Estado funcional y reglas de negocio históricas frente al roadmap: [`ROADMAP_OPERATIONAL_EXPENSES.md`](ROADMAP_OPERATIONAL_EXPENSES.md).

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
4. **Datos:** si hay Firestore nuevo, añadir servicio en `lib/data/services/`, repositorio en `lib/data/repositories/`, modelos en `lib/data/models/`; mappers compartidos Map→modelo en `lib/data/mappers/` solo si evitan duplicar fábricas en servicios transaccionales o alinean criterio con el repo; **sin** Firebase en controllers.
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

---

## Publicación APK y web (versión y despliegue)

Cuando el código estable viva en la rama acordada (p. ej. **`developer`**) y se quiera **subir build** a usuarios:

1. Desde la raíz del repo ejecutar: **`bash scripts/release_apk_and_web.sh`**.
2. El script **incrementa** la línea **`version:`** en [`pubspec.yaml`](../pubspec.yaml): sube el **patch** semántico (`major.minor.patch`) y el **build number** tras `+` (p. ej. `1.0.2+3` → `1.0.3+4`).
3. A continuación ejecuta `flutter pub get`, build **release** con **prod** y **`--dart-define=APP_FLAVOR=prod`** (ver [`scripts/release_apk_and_web.sh`](../scripts/release_apk_and_web.sh)) y **`firebase deploy --only hosting`**.
4. **Commitear** el cambio de `pubspec.yaml` (y `pubspec.lock` si aplica) **después** del script si se versiona ese release en el historial de Git, o seguir el flujo interno del equipo (tag, PR solo de versión, etc.).

**Android con flavors:** el proyecto define `prod` y `developer`. El script de release usa **`flutter build apk --release --flavor prod --dart-define=APP_FLAVOR=prod`** (ver [`FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md)).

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
