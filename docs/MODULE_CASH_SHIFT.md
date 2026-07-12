# Módulo «Cierre de caja» (`cash_shift/`)

Documentación de producto e implementación del turno diario de caja (apertura, operación, arqueo, conciliación bancaria y Reporte Z). Normas técnicas: [`ARCHITECTURE.md`](ARCHITECTURE.md). Contexto global: [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md). Referencia visual Stitch: [`stitch_cash_shift/README.md`](stitch_cash_shift/README.md).

**Guía para el usuario final:** [`GUIA_USO_APP.txt`](GUIA_USO_APP.txt), sección **3.3.4**.

---

## Objetivo de producto

Un turno de caja por negocio que:

- controla **cuándo** se puede vender o comprar (`hasValidOpenShift`);
- separa **caja mayor** (bóveda), **caja menor operativa** (cobros en efectivo del día) y **una cuenta banco** del turno;
- cierra con **arqueo físico** de la menor y **conciliación** del banco;
- deja **trazabilidad** (`shift_id` en movimientos) y **Reporte Z** (PDF).

---

## Entrada y rutas

| Destino | Ruta (`Routes`) | Origen habitual |
|--------|-----------------|-----------------|
| Cierre de caja | `CASH_SHIFT` | **Inventario** → acceso rápido **Cierre de caja** |
| Mismo | | Banner de recordatorio bajo panel de cuentas |
| Mismo | | Diálogo «turno vencido» al entrar al home |
| Mismo | | Notificación local (móvil) si hay turno abierto |

Bindings: `CashShiftBinding` y dependencias en `MainBindings` / `_ensureCashShiftDependencies` (`lib/core/bindings.dart`).

---

## Modelo de cuentas en el turno

| Rol | Firestore / UI | Uso |
|-----|----------------|-----|
| **Caja mayor** | `financial_accounts.is_caja_mayor` (efectivo o banco) | Cuenta principal del negocio: fondo de apertura sale de aquí (modelo operating); al cierre recibe consolidación desde la menor. No aparece en cobros de venta ni en el arqueo del wizard. Los módulos validan solo el flag, no el tipo de cuenta. |
| **Caja menor** | `operating_openings` en `cash_shifts` | Una menor por turno (UI actual); ventas en **efectivo** y egresos en efectivo del turno van aquí. |
| **Banco del turno** | `bank_operating_account_id` + saldos banco | Cobros/pagos digitales solo en esa cuenta; conciliación al cierre (no arqueo físico). |

**Apertura:** transferencia atómica mayor → menor (`balance_transfers`, nota «Fondo de apertura de turno») + snapshot de saldo bancario.

**Cierre:** transferencia menor → mayor del efectivo contado (`Consolidación al cierre de turno`); persistencia de arqueo y conciliación banco.

**Turnos legacy** (sin `operating_openings`): flujo anterior con `opening_balances` por cuenta; conviene cerrar y abrir turno nuevo.

---

## Reglas de calendario (apertura)

Implementadas en `lib/core/utils/financial/cash_shift_calendar_rules.dart` (UI + `CashShiftFirestoreService.openShift`):

| Situación | ¿Puede abrir nuevo turno? |
|-----------|---------------------------|
| Sin cierres previos | Sí |
| Último cierre **mismo día** que apertura y cierre (turno normal) | No — solo al **día siguiente** |
| Último cierre **vencido** (abierto día anterior, cerrado hoy) | **Sí el mismo día** del cierre (para operar el día actual) |
| Día posterior al último cierre | Sí |

---

## Enrutamiento de operaciones (`cash_shift_account_routing.dart`)

Con turno abierto y modelo operating:

- **Ventas efectivo:** solo cuentas en `operating_openings` (nunca caja mayor).
- **Ventas banco:** solo `bank_operating_account_id`.
- **Compras, gastos, pagos proveedor (efectivo):** caja menor del turno.
- **Compras, gastos, etc. (banco):** cuenta banco del turno.

Ayudantes: `default_operating_cash_account_id` en perfil; preselección si esa cuenta está en el turno.

---

## Estados de UI (`CashShiftPage`)

| Estado | Mobile | Web |
|--------|--------|-----|
| Sin caja mayor | `CashShiftEmptyScreen` | Igual |
| Caja cerrada | `CashShiftClosedMobile` — abrir, historial (10 últimos) | `CashShiftClosedWeb` |
| Turno abierto | `CashShiftOpenMobile` — KPIs, cerrar, movimientos | `CashShiftOpenWeb` + panel historial cerrados |

**Wizard de cierre (3–4 pasos):** resumen ledger → arqueo menores → conciliación banco (si aplica) → confirmación. Post-cierre: sheet/modal con Reporte Z y PDF.

**Navegación web:** `CashShiftPage` usa `CustomScaffold`, que muestra **AppBar con «Volver»** también en web (vuelve a Inventario). El botón cierra primero cualquier diálogo GetX abierto (p. ej. preview del Reporte Z) y luego sale de la ruta. Tras descargar el PDF desde el modal de cierre exitoso, el modal se cierra solo.

**Bloqueos:** `requireValidCashShiftForSaleLikeOperation` en ventas/compras; gate `showOverdueCashShiftDialogIfNeeded` en home.

---

## Firestore (`cash_shifts`)

Campos principales: `user_id`, `status` (`open`|`closed`), `opened_at`, `closed_at`, `main_account_id`, `operating_openings`, `bank_operating_account_id`, `bank_opening_balance_cop`, `bank_*_closing_*`, `opening_balances`, `expected_closing`, `counted_closing`, `variances`, `notes`, operador apertura/cierre.

**Reglas e índices:** [`firestore_rules_cash_shifts.md`](firestore_rules_cash_shifts.md). **Desplegar** reglas e índices en consola Firebase por entorno (prod / `pruebas_*` en developer).

---

## Capas

```
CashShiftController → CashShiftRepository
  → CashShiftFirestoreService (apertura/cierre transaccional)
  → CashShiftLedgerService (movimientos con shift_id)
  → CashShiftReportComposer (Reporte Z)
```

Sin Firebase directo en controllers. Sesión: `cash_shift_session.dart` (`activeCashShiftIdOrNull`, `requireValidCashShiftForSaleLikeOperation`).

**Orquestación UI** (no en controllers): carpeta `actions/` — `cash_shift_flow.dart`, `cash_shift_loading_dialog.dart`, `open_cash_shift_report_preview.dart`, `export_cash_shift_report_pdf.dart`.

**Widgets** agrupados por subflujo en `widgets/` (`shared/`, `open_shift/`, `shift_open/`, `shift_closed/`, `close_shift/`, `report_z/`, `mobile/`, `web/`). Referencia de convención: [`.cursor/rules/module-widgets-subfolders.mdc`](../.cursor/rules/module-widgets-subfolders.mdc).

---

## Compatibilidad web (Firestore)

En **`CashShiftFirestoreService.openShift`**, las consultas de turno abierto, historial de cerrados y reglas de calendario se ejecutan **antes** de `runTransaction`. Dentro de la transacción solo `transaction.get(DocumentReference)` y escrituras.

Motivo: en **web**, Firestore no permite `Query.get()` dentro de una transacción (solo lecturas por referencia de documento). Sin este orden, abrir caja en navegador lanzaba excepción en `FirebaseService.runTransaction`.

## Tests automatizados

| Archivo | Enfoque |
|---------|---------|
| `test/cash_shift_fake_firestore_test.dart` | Apertura, cierre, operating, calendario, banco |
| `test/cash_shift_calendar_rules_test.dart` | Reglas día posterior / cierre vencido |
| `test/cash_shift_account_routing_test.dart` | Cuentas permitidas por operación |
| `test/cash_shift_operating_utils_test.dart` | Utilidades operating |
| `test/cash_shift_arqueo_utils_test.dart` | Arqueo y counted closing |
| `test/cash_shift_report_utils_test.dart` | Utilidades reporte |
| `test/cash_shift_report_pdf_test.dart` | PDF Reporte Z |
| `test/cash_close_reminder_test.dart` | Recordatorio de cierre |
| `test/financial_account_caja_mayor_fake_firestore_test.dart` | Unicidad caja mayor |
| `test/cash_shift_closed_mobile_widget_test.dart` | Humo UI caja cerrada |

Ejecutar: `flutter test` (raíz del paquete).

---

## Archivos principales (`lib/modules/cash_shift/`)

| Pieza | Archivos |
|-------|----------|
| Página | `pages/cash_shift_page.dart`, `cash_shift_body_mobile.dart`, `cash_shift_body_web.dart` |
| Controladores | `controllers/cash_shift_controller.dart`, `close_cash_shift_wizard_controller.dart`, `cash_close_reminder_controller.dart` |
| Flujos / acciones | `actions/cash_shift_flow.dart`, `actions/cash_shift_loading_dialog.dart`, `cash_shift_session.dart` |
| Apertura | `widgets/open_shift/open_shift_form.dart`, `widgets/mobile/sheet_open_shift_mobile.dart`, `widgets/web/modal_open_shift_web.dart` |
| Turno abierto / cerrado | `widgets/shift_open/*`, `widgets/shift_closed/*`, `widgets/mobile/cash_shift_open_mobile.dart`, `widgets/web/cash_shift_open_web.dart`, `widgets/mobile/cash_shift_closed_mobile.dart`, `widgets/web/cash_shift_closed_web.dart` |
| Cierre | `widgets/close_shift/*`, `widgets/web/close_shift/modal_close_shift_wizard.dart`, `widgets/mobile/close_shift/sheet_close_shift_wizard.dart` |
| Post-cierre | `widgets/web/modal_shift_closed_web.dart`, `widgets/mobile/sheet_shift_closed_mobile.dart` |
| Reporte Z | `actions/export_cash_shift_report_pdf.dart`, `actions/open_cash_shift_report_preview.dart`, `widgets/report_z/*`, `widgets/web/report_z_preview_web.dart`, `widgets/mobile/report_z_preview_mobile.dart` |
| Compartidos | `widgets/shared/cash_shift_empty_screen.dart`, `widgets/shared/cash_shift_sheet_helpers.dart` |
| Barrel | `cash_shift.dart` |

Utils core: `lib/core/utils/financial/cash_shift_*.dart`, `cash_close_reminder_utils.dart`. Scaffold de la página: `lib/core/widgets/content/custom_scaffold.dart` (AppBar + «Volver» en web y móvil).

## Limitaciones y evolutivos

- Historial en UI: **últimos 10** cierres (stream trae hasta 50); sin pantalla de historial completo con filtros.
- Mobile con turno abierto: sin panel de historial (sí en web).
- Turnos abiertos antes del modelo mayor/menor: cerrar y abrir turno nuevo para routing coherente.
- Anulación de ventas con reverso de `shift_id`: backlog global.
- Reportes agregados por turno: [`ROADMAP_REPORTS_DASHBOARD.md`](ROADMAP_REPORTS_DASHBOARD.md).

---

## Actualizaciones recientes (jun 2026)

| Área | Cambio |
|------|--------|
| **Estructura** | Flujos en `actions/`; widgets en subcarpetas (`shared/`, `open_shift/`, `shift_open/`, `shift_closed/`, `close_shift/`, `report_z/`, `mobile/`, `web/`). Renombre `sheet_open_shift_mobile.dart`. |
| **Web — navegación** | `CustomScaffold` muestra AppBar con «Volver» en web; cierra diálogos GetX antes de salir de la ruta. Preview Reporte Z usa `Navigator.pop` del contexto del diálogo + `PopScope`. Modal post-cierre cierra al descargar PDF. |
| **Web — Firestore** | `openShift`: consultas de turno abierto/cerrados y reglas de calendario **fuera** de `runTransaction` (web no permite `Query.get()` dentro de transacción). |
| **UI** | Botón «Compartir Reporte (Z)» en dos líneas en modal de cierre web. Scroll en pantallas `CashShiftOpenWeb` / `CashShiftClosedWeb`. |
| **Convención** | Regla Cursor [`.cursor/rules/module-widgets-subfolders.mdc`](../.cursor/rules/module-widgets-subfolders.mdc) con árbol de referencia `cash_shift`. |

---

## Cierre de módulo (checklist)

| Criterio | Estado |
|----------|--------|
| Doc módulo | Este archivo + GUIA §3.3.4 + ayuda `cash_shift` |
| Tests | Ver tabla arriba; `flutter test` en verde |
| `PROJECT_CONTEXT.md` | Sección `cash_shifts` + implementado |
| Firestore | Reglas + índices en doc; **desplegar en Firebase** |
| Capas | Controller → Repository → Service; sin Firebase en controllers |
| Release notes | `app_release_notes.dart` versión publicada |
