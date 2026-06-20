---
name: Cierre caja diario
overview: Implementar el módulo completo de cierre de caja (turnos `cash_shifts`, caja mayor única, edición de cuentas, bloqueo post-cierre, Reporte Z y notificación local diaria con hora configurable por el dueño), siguiendo la arquitectura Controller → Repository → Service y el roadmap POS Fase 2.
todos:
  - id: caja-mayor-model
    content: Añadir is_caja_mayor al modelo, servicio create/update con unicidad transaccional y tests
    status: completed
  - id: account-edit-ui
    content: "UI cuentas según Stitch 01–03: badge Caja mayor, chip Cierre de caja, diálogos crear/editar"
    status: completed
  - id: cash-shift-data
    content: Crear colección cash_shifts, modelos, CashShiftFirestoreService y repository
    status: completed
  - id: cash-shift-ui
    content: "CashShiftPage + wizard cierre (Stitch 04–11): sheets móvil, modales web, ResponsivePageWidth"
    status: completed
  - id: shift-id-ops
    content: Adjuntar shift_id a ventas y demás movimientos; calcular expected_closing al cerrar
    status: completed
  - id: block-sales
    content: "Bloqueo ventas + turno vencido: obligar cierre del día anterior antes de vender/abrir nuevo turno"
    status: completed
  - id: reporte-z
    content: Reporte Z PDF + preview (Stitch 12); sheet/modal éxito post-cierre (Stitch 11)
    status: completed
  - id: notifications
    content: "Recordatorio: push nativo + banner web en InventoryPage (Stitch 14, 07)"
    status: completed
  - id: docs-tests
    content: Reglas Firestore, PROJECT_CONTEXT, GUIA_USO, help, release notes y flutter test
    status: completed
isProject: false
---

# Módulo de cierre de caja del día

## Contexto actual

- Las cuentas viven en `financial_accounts` ([`financial_account_model.dart`](lib/data/models/financial/financial_account_model.dart)): `name`, `account_type`, `current_balance`, `is_active`. **No hay** `is_caja_mayor` ni edición de metadatos (solo alta y baja lógica).
- **No existe** infraestructura de notificaciones (`pubspec.yaml` sin `flutter_local_notifications`).
- El roadmap POS Fase 2 ([`docs/POS/roadmap_pos_e-commerce_3ea5387e.plan.md`](docs/POS/roadmap_pos_e-commerce_3ea5387e.plan.md)) define `cash_shifts`, `shift_id` en ventas, arqueo y Reporte Z — **ninguno implementado aún**.

```mermaid
flowchart TD
  subgraph accounts [Cuentas]
    FA[financial_accounts]
    CM[is_caja_mayor única]
  end
  subgraph shifts [Turnos]
    CS[cash_shifts open]
    Close[Cierre con arqueo]
    CS --> Close
  end
  subgraph ops [Operaciones]
    Sales[sales + shift_id]
    Purchases[purchases/expenses con shift_id]
  end
  FA --> CM
  CS --> Sales
  CS --> Purchases
  Notif[Notificación diaria] --> Close
  Close --> Block[Bloqueo ventas hasta nuevo turno]
```

---

## Referencias UI — Stitch (`docs/stitch_cash_shift/`)

**Fuente de verdad visual** para implementación Flutter. No hay integración directa con Google Stitch; usar PNG/HTML locales del repo.

| Recurso | Ruta |
|---------|------|
| Guía general | [`docs/stitch_cash_shift/README.md`](docs/stitch_cash_shift/README.md) |
| Mobile 360×800 | [`docs/stitch_cash_shift/MOBILE/DESIGN.md`](docs/stitch_cash_shift/MOBILE/DESIGN.md) + PNGs `MOBILE/NN_*.png` |
| Web 1280×900 | [`docs/stitch_cash_shift/WEB/DESIGN.md`](docs/stitch_cash_shift/WEB/DESIGN.md) + PNGs `WEB/NN_*.png` |
| HTML de referencia | [`docs/stitch_cash_shift/_incoming/`](docs/stitch_cash_shift/_incoming/) (opcional, no commitear URLs Stitch) |

**Tokens obligatorios:** solo `AppDesignColors` y `AppDesignTextStyles` (YAML en cada `DESIGN.md`). Montos COP con `.toCOP` (`$ 1.234.567`, sin decimales).

### Shell de páginas — `CustomScaffold`

Todas las **pantallas de ruta** del módulo (no sheets/modales) deben usar [`CustomScaffold`](lib/core/widgets/content/custom_scaffold.dart) exportado en [`widgets.dart`](lib/core/widgets/widgets.dart). **No** usar `Scaffold` + `AppBar` ad-hoc.

| Aspecto | Mobile (`!kIsWeb`) | Web (`kIsWeb`) |
|---------|-------------------|----------------|
| AppBar | Sí — `title`, `leading` (default `Get.back`), `actions` opcionales | **No** — el título va dentro de `bodyWeb` |
| Cuerpo | `ResponsivePageWidth(child: bodyMobile)` | `bodyWeb` directo (sin `ResponsivePageWidth` extra) |
| Padding scaffold | `16` en los cuatro lados | `LTRB: 140, 42, 140, 72` (alineación con contenido web del home) |
| Título página | `AppBar` → p. ej. «Cierre de caja» | Primera fila de `bodyWeb`: `semiboldInter20()` o `boldInter18()` + acciones inline si aplica |
| **Navegación global** | **Sin** `HomeBottomNavigationBar` | **Sin** `NavigationRail` ni `HomeNavigationRail` |

**Pantalla aislada (obligatorio):** `CashShiftPage` y `CashShiftReportPreviewPage` son rutas **fuera del shell** [`HomePage`](lib/modules/home/pages/home_page.dart) — mismo patrón que [`BalanceTransferPage`](lib/modules/balance_transfer/pages/balance_transfer_page.dart): `GetPage` en [`app_pages.dart`](lib/core/routes/app_pages.dart) + `Get.toNamed(Routes.CASH_SHIFT)`. Al entrar, el usuario **no ve** la barra inferior (móvil) ni el rail (web). Salida única: **back** (AppBar móvil o control equivalente en `bodyWeb`). **No** pasar `bottomNavigationBar` a `CustomScaffold`.

**Aplica a:** `CashShiftPage` (04–07), `CashShiftReportPreviewPage` (12) y cualquier página navegable del módulo.

**Patrón recomendado** — extraer cuerpos a widgets privados o archivos separados:

```dart
CustomScaffold(
  title: 'Cierre de caja',
  actions: [/* historial, ayuda */],
  bodyMobile: CashShiftBodyMobile(...),  // columna única, scroll
  bodyWeb: CashShiftBodyWeb(...),        // 2 columnas en turno abierto (Stitch 07)
)
```

- **Mobile `bodyMobile`:** una columna; banner, card caja mayor, KPIs, recordatorio, CTA «Cerrar caja» / «Abrir caja».
- **Web `bodyWeb`:** título «Cierre de caja» en contenido; layout 2 columnas según ASCII en [`WEB/DESIGN.md`](docs/stitch_cash_shift/WEB/DESIGN.md) (izq. estado + KPIs, der. recordatorio + historial). Pantalla **fullscreen** sin menú lateral ni barra inferior.
- **Sheets y modales (06, 08–11):** fuera de `CustomScaffold`; mantener `RoundedDraggableSheetShell` (móvil) y `CustomAlertDialog` / modal centrado (web).

### Mapeo pantalla Stitch → implementación Flutter

| # | Pantalla | Mobile | Web | Widget / patrón Flutter | Mockup |
|---|----------|--------|-----|-------------------------|--------|
| 01 | Panel cuentas | extensión home | `Wrap` / grid chips | [`FinancialAccountsSection`](lib/modules/financial/pages/financial_accounts_section.dart) + badge «Caja mayor», edit en [`AccountChip`](lib/modules/financial/widgets/account_chip.dart), chip «Cierre de caja» | código |
| 02 | Nueva cuenta + switch caja mayor | `CustomAlertDialog` | modal centrado | Extender [`CreateAccountDialogContent`](lib/modules/financial/widgets/create_account_dialog.dart) | `02_dialog_nueva_cuenta.png` |
| 03 | Editar cuenta | `CustomAlertDialog` | modal centrado | Nuevo `edit_account_dialog.dart` | `03_dialog_editar_cuenta.png` |
| 04 | Sin caja mayor | `CustomScaffold` empty | `bodyWeb` centrado | `CashShiftPage` + `CashShiftBodyMobile` / `CashShiftBodyWeb` | `04_cash_shift_sin_caja_mayor.png` |
| 05 | Caja cerrada + historial | `CustomScaffold` | `bodyWeb` 2 columnas | Mismo shell; sin turno `open` + lista turnos cerrados | `05_cash_shift_caja_cerrada.png` |
| 06 | Apertura turno | bottom sheet ~70% | modal ~520px | `open_cash_shift_sheet.dart` + `RoundedDraggableSheetShell` / `CustomAlertDialog` web | `06_sheet_abrir_caja.png` / `06_modal_abrir_caja.png` |
| 07 | Turno abierto + recordatorio | `CustomScaffold` columna | `CustomScaffold` 2 cols | `bodyMobile` / `bodyWeb`: banner, card caja mayor, KPIs, recordatorio | `07_cash_shift_turno_abierto.png` |
| 08 | Cierre paso 1/3 resumen | sheet ~80% | modal 640px | `close_cash_shift_wizard` paso 1 — tabla movimientos por cuenta | `08_sheet_cierre_paso1_resumen.png` / `08_modal_cierre_paso1_resumen.png` |
| 09 | Cierre paso 2/3 arqueo | bottom sheet | modal 720px | Paso 2 — `PriceInputField` contado, `VarianceBadge`, notas si ≠ 0 | `09_sheet_cierre_paso2_arqueo.png` / `09_modal_cierre_paso2_arqueo.png` |
| 10 | Cierre paso 3/3 confirmar | bottom sheet | modal 640px | Paso 3 — resumen 2 cols + confirmación | `10_sheet_cierre_paso3_confirmar.png` / `10_modal_cierre_paso3_confirmar.png` |
| 11 | Éxito post-cierre | sheet / modal | modal ~480px | `CashShiftClosedSheet` — Ver resumen / Compartir PDF | `11_sheet_turno_cerrado.png` / `11_modal_turno_cerrado.png` |
| 12 | Preview Reporte Z | `CustomScaffold` scroll | `CustomScaffold` ancho modal-like | `CashShiftReportPreviewPage` — `bodyMobile` / `bodyWeb` + PDF builder | `12_reporte_z_preview.png` |
| 13 | Bloqueo ventas | snackbar + diálogo | igual | [`SalesController`](lib/modules/sales/controllers/sales_controller.dart) — `CustomSnackbar` + `CustomAlertDialog` «Abrir caja» | código |
| 14 | Recordatorio web | — | banner | Widget en [`InventoryPage`](lib/modules/inventory/pages/inventory_page.dart) bajo `FinancialAccountsSection`, fondo `warningSurface` | código |

### Patrones responsive (mobile vs web)

| Flujo | Mobile (< 600px) | Web (≥ 600px) |
|-------|------------------|---------------|
| Páginas 04–07, 12 | `CustomScaffold` + AppBar + `bodyMobile` en columna | `CustomScaffold` sin AppBar + título en `bodyWeb` + layout 2 cols donde aplique |
| Apertura / éxito cierre | `Get.bottomSheet` + `RoundedDraggableSheetShell` | Modal centrado (`LayoutService.dialogMaxW`) |
| Wizard cierre pasos 8–10 | Bottom sheet 80% alto, stepper en header | Modal centrado + overlay `rgba(0,0,0,0.4)`, tablas horizontales (ancho 640–720px) |
| Panel cuentas | chips scroll horizontal (existente) | `Wrap` 2–3 columnas (existente en `FinancialAccountsSection`) |
| Recordatorio | notificación local + switch en `CashShiftPage` (`bodyMobile`) | banner in-app (14) + switch en `bodyWeb` (sin push) |

### Restricciones de diseño (obligatorio al implementar)

- **Navegación:** `CashShiftPage` es **ruta independiente** (`Get.toNamed`), **sin** bottom navbar (móvil) **ni** NavigationRail (web). El menú principal solo existe en `HomePage`. Salida: back. **No** `bottomNavigationBar` en `CustomScaffold`. No es tab del home.
- **Sin inventar UI:** no sidebar Tablero/Reportes/Config POS; no tabs Caja/Historial/Ajustes; no KPI «+X % vs ayer» en caja mayor; **no** `Scaffold` manual en páginas del módulo.
- **Sheets:** handle `outlineVariant`, título `semiboldInter20()`, footer `PrimaryButton` / `OutlinedPrimaryButton`.
- **Componentes nuevos reutilizables** (extraer a `lib/modules/cash_shift/widgets/` o `core/widgets/` si transversal):
  - `VarianceBadge` — Cuadra (`successSurface`/`onSuccess`) · Sobrante (`warningSurface`/`onWarning`) · Faltante (`errorSurface`/`error`)
  - `CashShiftKpiCard` — ventas/gastos/neto del turno
  - `CashShiftReminderBanner` — web (`warningSurface`) y móvil (variante en página 07)

### Orden de implementación UI (alineado con exportación Stitch)

1. `07` turno abierto → `09` arqueo → `01` panel cuentas
2. `05` + `06` caja cerrada + abrir
3. `08` + `10` wizard pasos 1 y 3 (web obligatorio en 08–10)
4. `02`–`03` diálogos cuenta
5. `11`–`12` éxito + Reporte Z
6. `13`–`14` bloqueos y banner web

---

## Dónde ir al cierre de caja (puntos de acceso)

| # | Dónde | Quién | Cuándo |
|---|--------|-------|--------|
| 1 | **Chip «Cierre de caja»** en [`FinancialAccountsSection`](lib/modules/financial/pages/financial_accounts_section.dart) (pestaña **Inventario**, junto a Ingresar / Transferir / Historial) | Dueño | Acceso voluntario en cualquier momento |
| 2 | **Notificación local** (hora configurada, p. ej. 22:00) — tap abre `Routes.CASH_SHIFT` | Dueño | Fin del día si sigue habiendo turno `open` |
| 3 | **Banner web** (Stitch 14) debajo del panel de cuentas en [`InventoryPage`](lib/modules/inventory/pages/inventory_page.dart) | Dueño | Turno `open` y hora ≥ recordatorio |
| 4 | **Diálogo bloqueante** al abrir la app o el home si hay **turno vencido** (ver abajo) | Dueño (cerrar) / Ayudante (solo aviso) | Día siguiente sin cierre del día anterior |
| 5 | **Bloqueo al vender** (Stitch 13): `CustomAlertDialog` en ventas si no hay turno válido o hay turno vencido | Todos | Al intentar `confirmSale` |
| 6 | **CTA en diálogo de ventas** sin turno: «Abrir caja» / «Ir a cierre» → `Routes.CASH_SHIFT` | Dueño | Mismo momento que (5) |

El chip (1) es el **acceso principal** y permanente. Los demás son recordatorios o **obligación** cuando el negocio quedó con caja abierta.

**RBAC:** chip, apertura, cierre y recordatorio — solo **dueño** (`canManageFinancialAccounts` o capacidad dedicada `canManageCashShift`). Ayudante no ve el chip; si hay turno vencido, ventas bloqueadas con mensaje claro.

---

## Turno no cerrado al día siguiente (cierre obligatorio)

**Sí, es el comportamiento recomendado** y queda en el plan: un turno `open` **pertenece al día en que se abrió**; si al cambiar la fecha calendaria (zona local del dispositivo) sigue `open`, pasa a estado **vencido** (`isOverdue` en controller: `opened_at` &lt; inicio del día actual).

```mermaid
flowchart TD
  Open[Turno open de ayer] --> NextDay[Usuario abre app al día siguiente]
  NextDay --> Gate[Diálogo bloqueante o banner crítico]
  Gate --> Owner{Dueño?}
  Owner -->|Sí| CloseWizard[Cerrar turno vencido wizard 08-10]
  Owner -->|Ayudante| BlockSales[Ventas bloqueadas hasta que cierre el dueño]
  CloseWizard --> Closed[status closed + Reporte Z]
  Closed --> OpenToday[Opcional: abrir turno de hoy 06]
  OpenToday --> Sell[Ventas permitidas]
```

### Reglas

| Regla | Comportamiento |
|-------|----------------|
| Un solo turno `open` | No se puede **abrir turno nuevo** mientras exista uno `open` (ayer o hoy) |
| Turno vencido | **Debe cerrarse primero** con arqueo completo (mismos pasos 08–10); el cierre registra `closed_at` real (puede ser al día siguiente) |
| Ventas con turno vencido | **Bloqueadas** para todos hasta cerrar (no seguir vendiendo «en el turno de ayer» sin cerrar) |
| Apertura del día | Tras cerrar el vencido, el dueño puede **Abrir caja** (06) para el día actual |
| UI turno vencido | En `CashShiftPage`: banner `warningSurface` — «Cierre pendiente del [fecha]»; CTA principal **Cerrar caja** (no «Abrir» hasta cerrar) |
| Recordatorio nocturno | Sigue activo el día del turno; al día siguiente el **gate** (4) sustituye al simple recordatorio |

### Implementación

- `CashShiftController`: `openShift`, `isShiftOverdue`, `overdueShiftDateLabel`.
- `HomeController.onReady` (o middleware ligero post-login): si `isShiftOverdue` → `showOverdueCashShiftDialog` (no dismissible salvo ir a cierre; ayudante: solo «Entendido» + texto contactar dueño).
- `SalesController.confirmSale`: rechazar si `!hasOpenShift` **o** `isShiftOverdue`.
- Tests: turno abierto ayer → venta falla → cierre OK → apertura hoy → venta OK.

---

## Fase 1 — Caja mayor y edición de cuentas

### Modelo y persistencia

- Añadir campo **`is_caja_mayor`** (`bool`, default `false`) en:
  - [`FinancialAccountModel`](lib/data/models/financial/financial_account_model.dart) + `fromMap`/`fromFirestore`
  - [`FinancialFirestoreService.createAccount`](lib/data/services/financial/financial_firestore_service.dart) y nuevo **`updateAccount`**
- **Reglas de negocio** (servicio, transacción Firestore):
  - Solo cuentas `account_type == cash` pueden ser caja mayor.
  - Máximo **una** cuenta activa con `is_caja_mayor == true` por `user_id`.
  - Al activar caja mayor en cuenta B, desactivar automáticamente en cualquier otra activa del mismo negocio.
  - No permitir crear con `is_caja_mayor: true` si ya existe otra activa (mensaje claro en UI).
- Actualizar schema en [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md) y doc de reglas [`docs/firestore_rules_roles.md`](docs/firestore_rules_roles.md).

### UI de cuentas (Stitch 01–03)

Referencia visual: [`MOBILE/02_dialog_nueva_cuenta.png`](docs/stitch_cash_shift/MOBILE/02_dialog_nueva_cuenta.png), [`03_dialog_editar_cuenta.png`](docs/stitch_cash_shift/MOBILE/03_dialog_editar_cuenta.png); tokens en [`MOBILE/DESIGN.md`](docs/stitch_cash_shift/MOBILE/DESIGN.md) (badge `primaryExtraLight` / `semiboldInter11(primaryDark)`).

- **Panel cuentas (01)** — extender [`financial_accounts_section.dart`](lib/modules/financial/pages/financial_accounts_section.dart):
  - Chip de acción «Cierre de caja» junto a Ingresar / Transferir / Historial → `Get.toNamed(Routes.CASH_SHIFT)`.
  - Sin mockup Stitch: seguir layout existente (`primaryExtraLight`, chips horizontales).
- **Crear cuenta (02)** — extender [`create_account_dialog.dart`](lib/modules/financial/widgets/create_account_dialog.dart):
  - Switch «Usar como caja mayor» (`IconTitleSwitchRow` o equivalente de `core/widgets`).
  - Visible solo si `type == cash`; deshabilitar + info card `primaryExtraLight` si ya hay caja mayor.
- **Editar cuenta (03)** — nuevo `edit_account_dialog.dart` (`CustomAlertDialog`):
  - Campos: nombre, toggle caja mayor (mismas reglas); **no** editar saldo ni tipo en v1.
  - Icono editar en [`account_chip.dart`](lib/modules/financial/widgets/account_chip.dart) (owner).
- **Badge «Caja mayor»** en chip designado; saldo `boldInter14(onSuccess)` según spec Stitch.

### Capa app

- `FinancialAccountsController`: `mainCashAccount` getter, `hasMainCashAccount`, `updateAccount(...)`.
- `FinancialRepository` → delegar `updateAccount`.
- Tests con `fake_cloud_firestore`: unicidad caja mayor, toggle al editar, rechazo en cuenta `bank`.

---

## Estado de implementación (actualizado)

| Fase | Estado | Notas |
|------|--------|-------|
| 1 Caja mayor + editar cuenta | ✅ | `is_caja_mayor`, diálogos, badge |
| 2 `cash_shifts` data layer | ✅ | modelos, servicio, repo, controller, bindings |
| 3 UI estados 04–07 + apertura 06 | ✅ | `CashShiftPage`, bodies mobile/web, sheets/modales wired |
| 4 Wizard cierre 08–10 + éxito 11 | ✅ | wizard mobile y web wired a `CloseCashShiftWizardController` |
| 5 `shift_id` + expected + bloqueo | ✅ | ledger, ventas/compras bloqueadas, `shift_id` en movimientos |
| 6 Reporte Z PDF + preview 12 | ✅ | DTO, composer, PDF builder, preview wired, éxito 11 con export |
| 7 Notificaciones + banner web 14 | ✅ | `CashCloseReminderService`, prefs Firestore, card 07, banner inventario |
| 8 Docs/tests finales | ✅ | GUIA §3.3.4, help, release notes v2.5.0+29, reglas, tests |

### Archivos UI conectados

- **Página:** `lib/modules/cash_shift/pages/cash_shift_page.dart`
- **Bodies:** `cash_shift_body_mobile.dart`, `cash_shift_body_web.dart`
- **Flujos:** `widgets/cash_shift_flow.dart`, `cash_shift_session.dart`
- **Wizard:** `controllers/close_cash_shift_wizard_controller.dart`
- **Ledger:** `data/services/financial/cash_shift_ledger_service.dart`

---

## Fase 2 — Turnos de caja (`cash_shifts`)

### Colección Firestore `cash_shifts`

Nuevo nombre en [`firebase_service.dart`](lib/data/services/general/firebase_service.dart): `collectionNameCashShifts`.

| Campo | Tipo | Notas |
|-------|------|-------|
| `user_id` | string | `businessUserId` |
| `status` | `open` \| `closed` | |
| `opened_by` / `opened_by_name` | string | auditoría |
| `opened_at` / `closed_at` | timestamp | |
| `main_account_id` | string | caja mayor al abrir |
| `opening_balances` | map accountId→int | COP al apertura |
| `expected_closing` | map accountId→int | calculado al cerrar |
| `counted_closing` | map accountId→int | ingresado por usuario |
| `variances` | map accountId→int | counted − expected |
| `notes` | string? | |
| `closed_by` / `closed_by_name` | string? | |

**Índices:** `user_id` + `status` + `opened_at` (desc).

### Nuevo módulo `lib/modules/cash_shift/`

Siguiendo checklist de [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md):

| Capa | Archivos |
|------|----------|
| Model | `lib/data/models/financial/cash_shift_model.dart`, `open_cash_shift_params.dart`, `close_cash_shift_params.dart` |
| Service | `lib/data/services/financial/cash_shift_firestore_service.dart` |
| Repository | ampliar [`financial_repository.dart`](lib/data/repositories/financial/financial_repository.dart) o `cash_shift_repository.dart` |
| Controller | `cash_shift_controller.dart` (permanent en [`bindings.dart`](lib/core/bindings.dart)) |
| UI | Ver tabla Stitch arriba: `cash_shift_page.dart` (`CustomScaffold`), `cash_shift_body_mobile.dart`, `cash_shift_body_web.dart`, sheets/modales wizard |

### Flujos (alineados con mockups Stitch 04–11)

**Apertura de turno (06)** — desde chip «Cierre de caja» en [`financial_accounts_section.dart`](lib/modules/financial/pages/financial_accounts_section.dart):
- Requiere caja mayor configurada; si no, CTA a editar/crear cuenta.
- Prellenar `opening_balances` con saldos actuales de cuentas `cash` activas (editable).
- Validar: no puede haber otro turno `open` para el mismo negocio.

**Estados de `CashShiftPage`:**
- **04** sin caja mayor: empty state + CTA a diálogo cuenta.
- **05** caja cerrada: historial de turnos; botón «Abrir caja».
- **07** turno abierto: banner `successSurface`, card caja mayor con saldo `extraBoldManrope28()`, KPIs ventas/gastos/neto, sección recordatorio (switch + time picker).

**Cierre de turno — wizard 3 pasos (08–10):**
1. **Paso 1:** tabla resumen movimientos por cuenta (mobile: lista; web: tabla en modal 640px).
2. **Paso 2:** arqueo — columnas Esperado | Contado (`PriceInputField`) | Diferencia (`VarianceBadge`); notas obligatorias si varianza ≠ 0.
3. **Paso 3:** confirmación 2 columnas + checkbox; footer «Volver» / `PrimaryButton` «Cerrar caja».
4. Persistir `status: closed`, `closed_at`, mapas finales.
5. **11** sheet/modal éxito: «Turno cerrado» + Compartir PDF / Ver resumen.

**Responsive:** mobile = `RoundedDraggableSheetShell` (~70–80% alto); web = modal centrado con overlay (spec en [`WEB/DESIGN.md`](docs/stitch_cash_shift/WEB/DESIGN.md) sección «Modal wizard»).

**Cálculo de `expected_closing`** (servicio dedicado, testeable):

```
expected[account] = opening[account]
  + ventas (payment_splits → account) en el turno
  + ingresos externos (account_balance_credits)
  + transferencias entrantes
  − compras, gastos operativos, pagos proveedor, abonos fiado, transferencias salientes, retiros utilidad
```

Consultar colecciones existentes filtrando por `shift_id` (Fase 3) y rango `opened_at`–`closed_at` como respaldo.

### `shift_id` en operaciones

Añadir campo opcional **`shift_id`** al persistir:
- [`SaveSaleParams`](lib/data/models/sales/save_sale_params.dart) + [`SalesFirestoreService.saveSale`](lib/data/services/sales/sales_firestore_service.dart)
- Compras, gastos operativos, transferencias, ingresos externos (mismo patrón en sus servicios transaccionales)

`CashShiftController` expone `openShiftId`; los controllers de venta/compra leen el turno abierto y lo adjuntan automáticamente.

### Bloqueo post-cierre y turno vencido (Stitch 13)

- Si **no hay turno `open`**: bloquear `confirmSale` → diálogo «Abrir caja» (dueño).
- Si hay turno **`open` vencido** (día anterior sin cerrar): bloquear ventas y compras sensibles; forzar flujo de cierre (sección **Turno no cerrado al día siguiente**).
- Tras cierre exitoso: bloqueo hasta **abrir turno del día** (06).
- Owner puede abrir nuevo turno solo si no queda otro `open`; ayudante opera solo con turno `open` **del día actual** (no vencido).

---

## Fase 3 — Reporte Z (Stitch 11–12)

- DTO `CashShiftReportData` + `CashShiftReportPdfBuilder` siguiendo [`debtor_statement_pdf_builder.dart`](lib/core/utils/pdf/debtor_statement_pdf_builder.dart).
- **Preview (12):** `CashShiftReportPreviewPage` — scroll con mismas secciones que el PDF; mobile sheet alto o página; web modal 720px.
- Contenido: período del turno, ventas totales, desglose por método/cuenta, movimientos no-venta, arqueo (esperado vs contado vs diferencia), caja mayor destacada.
- **Éxito (11):** tras cerrar, `CashShiftClosedSheet` / modal con **Ver resumen** → preview 12 y **Compartir PDF** vía [`pdf_bytes_delivery.dart`](lib/core/utils/pdf/pdf_bytes_delivery.dart).
- **Nota:** anulaciones de venta (`cancelSale`) siguen en backlog POS; el reporte mostrará 0 anulaciones hasta que existan.

---

## Fase 4 — Notificación diaria configurable

### Dependencias (`pubspec.yaml`)

- `flutter_local_notifications`
- `timezone` + `flutter_timezone` (programación diaria con zona local)
- `permission_handler` (solicitud `POST_NOTIFICATIONS` Android 13+)

### Servicio `CashCloseReminderService` (`lib/core/services/`)

- Init en [`main.dart`](lib/main.dart) tras Firebase.
- Canal Android «Cierre de caja»; permisos iOS/Android.
- `scheduleDailyReminder(hour, minute)` con `zonedSchedule` (modo `matchDateTimeComponents: time`).
- Reprogramar al: iniciar app, cambiar hora en ajustes, cambiar zona horaria.
- Payload de tap → deep link a `Routes.CASH_SHIFT` (nueva ruta en [`app_pages.dart`](lib/core/routes/app_pages.dart)).

### Preferencias del dueño

Campos en `users/{ownerUid}` (Firestore, solo owner escribe):

- `cash_close_reminder_enabled` (bool, default `true`)
- `cash_close_reminder_hour` (int, default `22`)
- `cash_close_reminder_minute` (int, default `0`)

UI según Stitch **07** (switch + time picker en `CashShiftPage`) y **14** (web):

- **Móvil / nativo:** `CashCloseReminderService` + permisos; tap notificación → `Routes.CASH_SHIFT`.
- **Web (14):** banner `CashShiftReminderBanner` en [`inventory_page.dart`](lib/modules/inventory/pages/inventory_page.dart), **debajo** de `FinancialAccountsSection`, fondo `warningSurface`, texto `semiboldInter14(onWarning)` — visible si turno `open` y hora local ≥ configurada.
- Persistir preferencias vía [`user_firestore_service.dart`](lib/data/services/auth/user_firestore_service.dart) (`cash_close_reminder_*`).

### Manifest / plist

- Android: `POST_NOTIFICATIONS`, receivers del plugin.
- iOS: descripción de uso de notificaciones en `Info.plist`.

---

## Fase 5 — Documentación y cierre de módulo

- [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md): feature implementada, campos nuevos, flujo operativo.
- [`docs/GUIA_USO_APP.txt`](docs/GUIA_USO_APP.txt): sección cierre de caja (caja mayor, apertura, cierre, recordatorio).
- [`lib/modules/help/data/help_catalog.dart`](lib/modules/help/data/help_catalog.dart): entrada de ayuda.
- [`lib/core/release_notes/app_release_notes.dart`](lib/core/release_notes/app_release_notes.dart): novedades de versión.
- `flutter test` con suites nuevas: caja mayor, turno open/close, expected balance, venta con `shift_id`, bloqueo sin turno.
- Doc reglas Firestore para `cash_shifts`.

---

## Orden de implementación recomendado

1. **Caja mayor + editar cuenta** (Stitch 02–03 + extensión 01)
2. **`cash_shifts` data layer** (modelos, servicio, repository)
3. **`CashShiftPage` estados 04–07** + sheet/modal apertura 06
4. **Wizard cierre 08–10** + éxito 11 (mobile sheet / web modal)
5. **`shift_id` + expected balance + bloqueo ventas** (13)
6. **Reporte Z** preview 12 + PDF
7. **Notificaciones** + banner web 14 + recordatorio en 07
8. **Docs, tests, release notes** (+ marcar checklists en `MOBILE/DESIGN.md` y `WEB/DESIGN.md` al cerrar cada pantalla)

## Riesgos y decisiones

| Tema | Decisión |
|------|----------|
| Turno por día vs manual | Un turno `open` a la vez; **cierre obligatorio** si sigue abierto al día siguiente (`isShiftOverdue`); luego abrir turno del día nuevo |
| Puntos de acceso | Chip en panel cuentas (principal) + notificación + banner web + gate al abrir app + bloqueo ventas |
| Caja mayor en banco | No permitido — solo `cash` |
| Ayudante y cierre | Solo **owner** gestiona cuentas, apertura/cierre y hora de recordatorio; ayudante opera ventas dentro del turno abierto |
| Datos legacy | Ventas/compras sin `shift_id` quedan fuera del arqueo del turno (solo movimientos con `shift_id`) |
| Alcance PDF recibo por venta | Fuera de este módulo (POS Fase 2.2); solo Reporte Z de cierre |

## Archivos principales a tocar

- **Diseño (referencia, no código):** [`docs/stitch_cash_shift/`](docs/stitch_cash_shift/)
- Modelos/servicios: [`financial_account_model.dart`](lib/data/models/financial/financial_account_model.dart), [`financial_firestore_service.dart`](lib/data/services/financial/financial_firestore_service.dart), nuevo `cash_shift_firestore_service.dart`
- UI cuentas (01–03): [`financial_accounts_section.dart`](lib/modules/financial/pages/financial_accounts_section.dart), [`account_chip.dart`](lib/modules/financial/widgets/account_chip.dart), `create_account_dialog.dart`, `edit_account_dialog.dart`
- UI cierre (04–12): `lib/modules/cash_shift/pages/cash_shift_page.dart` (**`CustomScaffold`**), `cash_shift_body_mobile.dart`, `cash_shift_body_web.dart`, `widgets/` (wizard, variance badge, KPI cards, closed sheet, report preview)
- Banner web (14): [`inventory_page.dart`](lib/modules/inventory/pages/inventory_page.dart)
- Ventas (13): [`sales_controller.dart`](lib/modules/sales/controllers/sales_controller.dart), [`sales_firestore_service.dart`](lib/data/services/sales/sales_firestore_service.dart)
- Infra: [`main.dart`](lib/main.dart), [`bindings.dart`](lib/core/bindings.dart), [`app_pages.dart`](lib/core/routes/app_pages.dart), `pubspec.yaml`
