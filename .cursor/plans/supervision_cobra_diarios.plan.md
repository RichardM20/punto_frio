---
name: Supervisión Cobra Diarios
overview: "Plan para que el dueño supervise la actividad de ayudantes en Cobra diarios: filtro por operador en el listado existente más una pantalla de resumen por ayudante, reutilizando `operator_user_id` / `operator_name` ya persistidos en Firestore."
todos:
  - id: operator-utils
    content: Crear DailyLendingOperatorOption + aggregateDailyLendingByOperator (uid-based)
    status: pending
  - id: phase1-filter
    content: "Fase 1: filtro chips en DailyLendingController + UI mobile/web + badge operador"
    status: pending
  - id: phase2-supervision
    content: "Fase 2: DailyLendingSupervisionPage, ruta dueño, KPIs por ayudante, deep-link a listado filtrado"
    status: pending
  - id: tests-docs
    content: Tests agregación/supervisión + MODULE_DAILY_LENDING, PROJECT_CONTEXT, GUIA, release notes
    status: pending
  - id: phase3-payments-audit
    content: "Fase 3 (opcional): operator en payments + métricas de abonos por operador"
    status: pending
isProject: false
---

# Supervisión Cobra diarios (dueño → ayudantes)

## Estado actual

```mermaid
flowchart LR
  subgraph assistant [Ayudante]
    A1[DailyLendingRepository]
    A1 -->|"operatorUserId = session.userId"| FS[(Firestore)]
  end
  subgraph owner [Dueño hoy]
    O1[DailyLendingRepository]
    O1 -->|"sin filtro operador"| FS
  end
  FS --> borrowers[loan_borrowers]
  FS --> loans[daily_loans]
```

- **Datos listos:** [`loan_borrower_model.dart`](lib/data/models/daily_lending/loan_borrower_model.dart) y [`daily_loan_model.dart`](lib/data/models/daily_lending/daily_loan_model.dart) ya tienen `operatorUserId` y `operatorName`; se escriben en [`daily_lending_firestore_service.dart`](lib/data/services/daily_lending/daily_lending_firestore_service.dart) al crear deudor/préstamo.
- **Repositorio:** [`daily_lending_repository.dart`](lib/data/repositories/daily_lending/daily_lending_repository.dart) filtra por operador **solo si** la sesión es ayudante (`_operatorFilter`). El dueño recibe **todo** el tenant sin distinguir quién operó.
- **UI:** el listado ([`borrowers_list.dart`](lib/modules/daily_lending/widgets/borrower_list/borrowers_list.dart)) no muestra operador ni filtro; el dueño no sabe qué cartera pertenece a cada ayudante.
- **Referencia a replicar (mejorada):** historial de ventas filtra por operador en cliente con `user_name` ([`history_sales_controller.dart`](lib/modules/sales/controllers/history_sales_controller.dart)). En cobra diarios usaremos **`operator_user_id` (uid)** para evitar colisiones de nombres.

## Brecha de auditoría (fase opcional)

Los abonos en `daily_loans/{id}/payments` **no** guardan quién registró el pago ([`daily_loan_payment_model.dart`](lib/data/models/daily_lending/daily_loan_payment_model.dart)). El préstamo sí tiene operador dueño de la cartera, pero si el dueño cobra un préstamo de un ayudante no queda trazabilidad del abono. Documentar como **Fase 3** (no bloquea Fases 1–2).

---

## Objetivo de producto

El dueño debe poder:

1. Ver **todos** los deudores/préstamos del negocio (como hoy).
2. **Filtrar** por operador (Todos / Yo / cada ayudante) en Cobra diarios.
3. Entrar a una **pantalla resumen** con KPIs por ayudante y acceso rápido a su cartera.
4. Identificar visualmente **quién gestiona** cada deudor en listados y detalle.

El ayudante **no cambia**: sigue viendo solo su `operator_user_id`.

---

## Arquitectura propuesta

```mermaid
flowchart TB
  subgraph ui [UI dueño]
    DL[DailyLendingPage]
    SUP[DailyLendingSupervisionPage]
    DL --> chips[FiltroOperadorChips]
    SUP --> cards[AssistantPortfolioCard x N]
  end
  subgraph domain [Dominio]
    CTRL[DailyLendingController]
    SUPCTRL[DailyLendingSupervisionController]
    AGG[daily_lending_operator_stats.dart]
  end
  subgraph data [Datos]
    REPO[DailyLendingRepository]
    PROF[UserProfileRepository]
  end
  chips --> CTRL
  cards --> SUPCTRL
  CTRL --> REPO
  SUPCTRL --> REPO
  SUPCTRL --> PROF
  SUPCTRL --> AGG
  REPO --> FS[(Firestore)]
```

---

## Fase 1 — Filtro por operador en listado existente

### 1.1 Dominio compartido

Crear util/DTO en `lib/core/utils/financial/` o `lib/modules/daily_lending/utils/`:

- `DailyLendingOperatorOption` — `{ id, label, isOwner }` con sentinel `kDailyLendingOperatorAll`.
- `buildDailyLendingOperatorOptions(ownerProfile, assistants)` — mismo patrón que ventas pero ids = **uid**.
- `aggregateDailyLendingByOperator(borrowers, loans)` — totales: deudores, préstamos activos, pendiente COP.

### 1.2 Repositorio

En [`daily_lending_repository.dart`](lib/data/repositories/daily_lending/daily_lending_repository.dart):

- Mantener `_operatorFilter` automático para ayudante.
- Para dueño: aceptar filtro **opcional** desde controller (no romper streams actuales):
  - Opción A (recomendada): cargar siempre todo el tenant en memoria y filtrar en controller (consistente con ventas; un solo stream).
  - Opción B: pasar `operatorUserId` a `watchBorrowers` / `watchLoans` cuando el dueño elige un ayudante (menos datos, requiere índice compuesto `user_id` + `operator_user_id`).

**Recomendación:** Opción A en v1 (menor riesgo; volúmenes de cobra diarios suelen ser acotados). Reevaluar Opción B si hay problemas de rendimiento.

### 1.3 Controller

Extender [`daily_lending_controller.dart`](lib/modules/daily_lending/controllers/daily_lending_controller.dart):

- `selectedOperatorId` (`RxString`, default `kDailyLendingOperatorAll`).
- `operatorFilterOptions` (cargar ayudantes vía `UserProfileRepository.fetchAssistantsForOwner` — solo si `AuthorizationService` / rol dueño).
- `visibleBorrowers` / totales: aplicar filtro por `borrower.operatorUserId` cuando hay selección.
- `activeRemainingForBorrower` sin cambio (ya usa `loans` filtrados implícitamente si filtras borrowers + loans juntos).

### 1.4 UI

- Widget reutilizable `DailyLendingOperatorFilterChips` (patrón [`history_sales_filter_operator_chips.dart`](lib/core/widgets/filters/custom/history_sales_filter_operator_chips.dart)) en:
  - [`daily_lending_body_mobile.dart`](lib/modules/daily_lending/widgets/mobile/daily_lending_body_mobile.dart)
  - [`daily_lending_body_web.dart`](lib/modules/daily_lending/widgets/web/daily_lending_body_web.dart)
- Mostrar chips **solo dueño** (`RoleCapabilities` / `UserSessionStorageService.role`).
- Columna/badge **Operador** en web (`BorrowersList` DataTable) y subtítulo en mobile (`BorrowerListItemCard`) cuando filtro = Todos.
- En detalle de préstamo ([`loan_summary_card.dart`](lib/modules/daily_lending/widgets/loan_detail/loan_summary_card.dart)): fila «Gestionado por» con `loan.operatorName`.

---

## Fase 2 — Pantalla resumen por ayudante

### 2.1 Ruta y acceso

- Nueva ruta dueño: `Routes.DAILY_LENDING_SUPERVISION` → `/daily_lending_supervision`.
- Middleware: `AuthMiddleware` + `ownerOnlyMiddleware` (como [`ASSISTANTS_MANAGEMENT`](lib/core/routes/app_pages.dart)).
- Binding: `DailyLendingSupervisionBinding` en [`bindings.dart`](lib/core/bindings.dart).
- Entradas (ambas):
  - AppBar / menú en [`DailyLendingPage`](lib/modules/daily_lending/pages/daily_lending_page.dart): «Resumen por ayudante» (solo dueño).
  - Enlace en [`AssistantsManagementPage`](lib/modules/roles/pages/assistants_management_page.dart): «Ver cartera Cobra diarios» por tile o botón global.

### 2.2 Pantalla

`DailyLendingSupervisionPage` + `DailyLendingSupervisionController`:

- Lista de tarjetas (mobile) / tabla (web) por operador:
  - Nombre (dueño + cada ayudante con permiso `access_daily_lending` activo).
  - Deudores activos con saldo.
  - Préstamos activos.
  - Total pendiente COP.
  - Última actividad (fecha del préstamo activo más reciente por `disbursedAt` / `createdAt`).
- Tap en fila → navegar a `DailyLendingPage` con query/deep-link `?operatorId=uid` **o** setear filtro vía `Get.put` / servicio de navegación compartido antes de `Get.toNamed(Routes.DAILY_LENDING)`.

### 2.3 Widgets

En `lib/modules/daily_lending/widgets/supervision/`:

- `assistant_portfolio_summary_card.dart` (mobile)
- `assistant_portfolio_summary_table.dart` (web)
- Reutilizar `DailyLendingSurfaceCard`, `AppDesignColors`, `AppDesignTextStyles`.

---

## Fase 3 — Auditoría de abonos (opcional, posterior)

- Al `registerPayment` en [`daily_lending_firestore_service.dart`](lib/data/services/daily_lending/daily_lending_firestore_service.dart): persistir `operator_user_id` / `operator_name` del usuario que cobra (sesión actual).
- Extender `DailyLoanPaymentModel` + PDF si aplica.
- En supervisión: contador «Abonos este mes» por operador (requiere query o agregación client-side de subcolecciones — evaluar costo).

---

## Reglas Firestore e índices

- Lectura: dueño ya lee todo el tenant (`user_id` = negocio). Sin cambio de reglas si filtro es client-side.
- Si se adopta filtro server-side (Opción B): índice compuesto en `loan_borrowers` y `daily_loans`: `user_id ASC`, `operator_user_id ASC`. Documentar en [`docs/MODULE_DAILY_LENDING.md`](docs/MODULE_DAILY_LENDING.md).

---

## Tests

| Test | Qué valida |
|------|------------|
| `test/daily_lending_operator_stats_test.dart` | Agregación por operador, filtro uid |
| `test/daily_lending_supervision_controller_test.dart` | Opciones dueño+ayudantes, totales |
| Extender tests existentes de calculator si no aplica | — |

Usar datos en memoria (modelos) para agregación; Firestore fake solo si se toca escritura de pagos (Fase 3).

---

## Documentación al cerrar (checklist módulo)

- [`docs/MODULE_DAILY_LENDING.md`](docs/MODULE_DAILY_LENDING.md) — sección «Supervisión dueño», filtro, ruta nueva.
- [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md) — backlog item marcado al implementar.
- [`docs/GUIA_USO_APP.txt`](docs/GUIA_USO_APP.txt) — §10 Cobra diarios: filtro y resumen por ayudante.
- [`app_release_notes.dart`](lib/core/release_notes/app_release_notes.dart) — bullet en próxima versión.
- Mockup Stitch opcional: `WEB-08` / `MOBILE-08` supervisión (referencia en [`docs/stitch_daily_lending/README.md`](docs/stitch_daily_lending/README.md)).

---

## Orden de implementación sugerido

1. Util agregación + opciones operador (uid).
2. Filtro chips + badge operador en listado (Fase 1).
3. Pantalla supervisión + navegación con filtro preaplicado (Fase 2).
4. Tests + docs.
5. Fase 3 abonos solo si se necesita trazabilidad fina de cobros.

## Fuera de alcance (explícito)

- Fiados / módulo `debts` (otro backlog).
- Reasignar cartera de un ayudante a otro (migración de `operator_user_id`).
- Notificaciones push al dueño por acciones de ayudantes.
