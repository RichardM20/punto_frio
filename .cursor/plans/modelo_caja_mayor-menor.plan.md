---
name: Modelo caja mayor-menor
overview: Evolución del módulo cash_shift hacia caja mayor + cajas menores operativas, conciliación bancaria (una cuenta banco por turno) y transferencias en apertura/cierre. APARCADO hasta terminar el flujo UI de cierre de caja.
status: completed
executeAfter: null
savedAt: "2026-06-17"
relatedPlan: ".cursor/plans/cierre_caja_diario_aa455f07.plan.md"
todos:
  - id: doc-gap-analysis
    content: Documentar en PROJECT_CONTEXT el modelo actual vs objetivo (caja mayor/menor)
    status: completed
  - id: shift-model-operating
    content: Extender CashShiftModel + Firestore con operating_openings, bank_operating_account_id y saldos banco
    status: completed
  - id: open-transfer
    content: "Apertura: transfer mayor→menor(es) + selector banco único con saldo inicial de conciliación"
    status: completed
  - id: routing-rules
    content: "Efectivo→menores del turno; banco→solo cuenta banco del turno; egresos efectivo→mayor"
    status: completed
  - id: assistant-cash-assign
    content: Campo default_operating_cash_account_id en perfil ayudante + UI alta/edición
    status: completed
  - id: close-consolidation
    content: "Cierre: arqueo menores + conciliación banco + transfer contado→mayor"
    status: completed
  - id: bank-reconciliation
    content: "Wizard paso conciliación banco: saldo app vs esperado ledger; variances y notas"
    status: completed
  - id: ledger-ui-report
    content: "Reporte Z: arqueo efectivo + bloque conciliación bancaria (apertura/cierre/diferencia)"
    status: completed
  - id: tests-migration
    content: Tests fake_firestore + guía migración turnos abiertos
    status: completed
isProject: true
---

# Modelo caja mayor / caja menor — estado actual y plan de alineación

## Estado y cuándo ejecutar

| Campo | Valor |
|-------|--------|
| **Estado** | **APARCADO** — no implementar hasta cerrar el flujo UI |
| **Disparador** | Usuario indica «ejecutar plan caja mayor-menor» o termina prerrequisitos UI |
| **Plan relacionado** | [cierre_caja_diario_aa455f07.plan.md](cierre_caja_diario_aa455f07.plan.md) |

### Prerrequisitos (flujo UI a terminar antes)

- Wizard de cierre mobile/web (Stitch 08–10) estable.
- Pantallas turno abierto/cerrado con datos reales y empty states (sin mockup).
- Reporte Z (preview + PDF) cerrado según plan de cierre diario.
- **Fase 4 pendiente:** recordatorio de cierre (`CashCloseReminderService`, switch/hora, banner web).
- Diálogo bloqueante de turno vencido al abrir la app.
- Docs/tests finales del módulo `cash_shift` en el plan de cierre diario.

> **Nota:** Este plan cambia reglas de negocio y servicios (apertura con transferencia, enrutamiento ventas/egresos, cierre con consolidación). La UI de apertura/cierre del plan anterior quedará obsoleta en parte; conviene no invertir más en la UI actual de «saldos por todas las cajas» más allá de lo necesario para el MVP visual.

---

## Alineación con un sistema POS

Sí: el modelo planificado sigue patrones habituales en POS de retail / licorería / bar:

| Concepto POS estándar | Equivalente en este plan |
|----------------------|---------------------------|
| **Apertura de turno / drawer open** | Abrir día: fondo desde bóveda → caja operativa (`operating_openings`) + snapshot banco |
| **Caja registradora / till** | Caja(s) menor(es) del turno — donde entra el efectivo de ventas del día |
| **Bóveda / caja fuerte** | Caja mayor (`is_caja_mayor`) — egresos en efectivo y consolidado al cierre |
| **Fondo de caja (float)** | Monto transferido mayor → menor al abrir; se repone o cierra en $0 al transferir todo al cierre |
| **Turno por operador / sesión** | Un `cash_shift` por negocio/día; ayudantes cobran en su caja menor asignada dentro del mismo turno |
| **Bloqueo sin turno abierto** | Ya implementado: `hasValidOpenShift` antes de vender |
| **Z report / cierre Z** | Reporte Z con ventas, movimientos, arqueo efectivo y conciliación banco |
| **Arqueo de cajón** | Paso 2a: conteo físico vs esperado en cajas menores |
| **Conciliación bancaria / settlement** | Paso 2b: saldo app bancaria vs movimientos registrados (Nequi, Bancolombia, etc.) |
| **Medios de pago** | Efectivo → till del turno; tarjeta/transferencia digital → cuenta banco del turno |
| **No mezclar bóveda y cajón** | Ventas en efectivo no van a caja mayor; compras en efectivo no salen del cajón del cajero |

**Qué es típico en POS y ya contemplamos:** turno diario, float, cierre con diferencias, reporte Z, un medio bancario operativo por sesión (común cuando el negocio cobra transferencias en una sola cuenta del día).

**Qué es evolutivo / propio del negocio (no todos los POS lo hacen igual):** varias cajas menores en un solo turno (varios ayudantes), transferencia automática al cierre mayor ← menor, y obligar una cuenta banco única por turno. Son decisiones válidas para control en negocio pequeño con dueño + ayudantes.

**Conclusión:** el diseño es coherente con un **POS con control de caja fuerte + cajón + conciliación**, no con un simple «una sola cuenta de efectivo para todo».

---

## Cómo funciona HOY (implementación actual)

```mermaid
flowchart TD
  subgraph open [Apertura]
    A1[Dueño abre turno] --> A2[Guarda snapshot opening_balances por cada cuenta efectivo]
    A2 --> A3[No mueve saldos en Firestore]
  end
  subgraph day [Durante el turno]
    B1[Venta / compra / gasto] --> B2[Usuario elige cuenta en payment_split]
    B2 --> B3[Movimiento afecta esa cuenta + shift_id]
  end
  subgraph close [Cierre]
    C1[Ledger agrega movimientos por cuenta] --> C2[Arqueo físico vs esperado]
    C2 --> C3[Guarda counted / variances]
    C3 --> C4[No transfiere automáticamente a caja mayor]
  end
  open --> day --> close
```

### Apertura
- Un solo turno `open` por negocio ([`cash_shift_firestore_service.dart`](lib/data/services/financial/cash_shift_firestore_service.dart) líneas 82–91).
- UI ([`sheet_open_sift_mobile.dart`](lib/modules/cash_shift/widgets/mobile/sheet_open_sift_mobile.dart), [`modal_open_shift_web.dart`](lib/modules/cash_shift/widgets/web/modal_open_shift_web.dart)): lista **todas** las cuentas `AccountType.cash` y pide un “saldo de apertura” por cada una.
- Solo persiste `opening_balances` en `cash_shifts`; **no** crea `balance_transfers` ni debita/credita cuentas.

### Durante el día
- Ventas, compras, gastos, etc. llevan `shift_id` y afectan la cuenta que el usuario elija en el tramo de pago ([`PaymentMethodAccountSelector`](lib/core/widgets/inputs/payment_method_account_selector.dart)).
- **No hay regla** que impida cobrar en caja mayor ni que obligue a usar una caja menor.
- Cuentas banco **no** aparecen en apertura, pero **sí** pueden recibir ventas si el usuario elige banco en el cobro; el ledger las incluye si tuvieron movimientos ([`cash_shift_ledger_service.dart`](lib/data/services/financial/cash_shift_ledger_service.dart)).

### Cierre
- El ledger calcula esperado = apertura + movimientos del turno por cuenta.
- Wizard paso 2 arquea **todas** las cuentas que aparecen en el ledger (cualquier efectivo o banco con movimiento).
- Al confirmar, solo actualiza el documento del turno; **no** consolida efectivo hacia caja mayor.

### Caja mayor hoy
- Una sola cuenta efectivo con `is_caja_mayor: true` ([`FinancialAccountsController.mainCashAccount`](lib/modules/financial/controllers/financial_accounts_controller.dart)).
- Los bancos **no pueden** ser caja mayor (validación en [`financial_firestore_service.dart`](lib/data/services/financial/financial_firestore_service.dart)).
- La UI de turno abierto muestra saldo y KPIs de la caja mayor, pero las ventas del día pueden haber ido a otra cuenta.

---

## Modelo deseado vs gaps

| Regla de negocio | Hoy | Gap |
|------------------|-----|-----|
| 1. Caja principal solo recibe lo vendido al cerrar | Ventas van a la cuenta elegida en cada cobro | Falta consolidación automática al cierre |
| 2. Cajas menores = efectivo no marcado como caja mayor; varias (por ayudante) | No existe concepto “caja menor” ni asignación por ayudante | Nuevo campo de cuenta operativa + reglas de cobro |
| 3. Caja principal solo para compras, pagos y gastos | Cualquier operación puede usar cualquier cuenta | Validación en UI + servicios |
| 4. Apertura: sacar fondo de caja mayor → caja menor seleccionada | Solo snapshot, sin transferencia | `balance_transfer` en `openShift` |
| 5. Bancos en el turno | Sin apertura banco; arqueo mezclado con efectivo si hay movimientos | Apertura con cuenta banco + saldo inicial; cierre con **conciliación** (saldo app vs esperado) |

**Decisión de cierre acordada:** transferir **todo lo contado** en cada caja menor → caja mayor (caja menor queda en $0).

**Decisión de cajas menores:** pueden ser varias; el dueño puede asignar una caja menor por ayudante.

**Decisión de banco (jun 2026):** **una sola** cuenta bancaria por turno, seleccionada al abrir el día, con saldo de apertura y **conciliación** al cierre (no arqueo físico).

### Reglas de enrutamiento de cuentas (acordado jun 2026)

Tabla única para implementar en UI (`PaymentMethodAccountSelector`, `AddPaymentSplitSheet`) y validación en servicios/repositorios:

| Operación | Método banco | Método efectivo |
|-----------|--------------|-----------------|
| **Ventas (cobro)** | **Solo** la cuenta `bank_operating_account_id` del turno abierto | **Solo** las cuentas en `operating_openings`; **prohibido** caja mayor y efectivo no abierto |
| **Compras, gastos, pagos proveedor, retiros** | **Solo** la cuenta banco del turno (misma que ventas) | **Solo** cuenta con `is_caja_mayor` |
| **Abonos fiado / ingresos** | Solo banco del turno (sugerido) | Menores del turno o mayor — validar con negocio al implementar |

**Ventas en efectivo — detalle:**
- El dropdown de cuenta **no** lista todas las cuentas de efectivo del negocio.
- Solo muestra las cuentas que el dueño **abrió explícitamente** en la apertura del turno (`operating_openings`: mapa `accountId → fondo`).
- La caja mayor (`is_caja_mayor`) **nunca** aparece como opción de cobro en ventas.
- Cualquier otra cuenta de efectivo que no se abrió ese día **tampoco** aparece (aunque exista y esté activa).
- Si el operador es ayudante, preseleccionar su `default_operating_cash_account_id` **solo si** esa cuenta está en `operating_openings`.

**Ejemplo concreto:**
- Cuentas efectivo: (1) Caja auxiliar, (2) **Caja mayor**, (3) Caja POS.
- En apertura el dueño transfiere fondo solo a la cuenta **3**.
- En ventas con método **efectivo**: el selector solo ofrece la cuenta **3**.
- En ventas con método **banco**: el selector solo ofrece la cuenta bancaria **seleccionada al abrir el día** (p. ej. Nequi Negocio), no las demás cuentas banco del negocio.

**Pagos en efectivo — detalle:**
- Siempre debitan la **caja mayor** (única fuente de egresos en efectivo del negocio).

**Banco operativo del turno — detalle:**
- Al **abrir el día**, el dueño elige **una** cuenta `AccountType.bank` y registra el **saldo de apertura** según la app/extracto bancario (snapshot; no mueve dinero en Firestore salvo que ya exista lógica de saldo en `financial_accounts`).
- Durante el turno, cobros y pagos con método **banco** solo pueden usar esa cuenta.
- Otras cuentas banco del negocio **no** aparecen en selectores mientras el turno esté abierto.

### Conciliación bancaria al cierre (no es arqueo físico)

Objetivo: verificar que lo registrado en el aplicativo durante el día cuadra con el saldo real de la cuenta bancaria operativa.

| Momento | Qué se guarda | Origen del dato |
|---------|---------------|-----------------|
| **Apertura** | `bank_operating_account_id`, `bank_opening_balance_cop` | Usuario lee saldo en app bancaria / extracto al iniciar el día |
| **Durante el día** | Movimientos con `shift_id` en esa cuenta (ledger) | Ventas, compras, gastos, etc. registrados en la app |
| **Cierre** | `bank_closing_balance_cop` (saldo según app bancaria) | Usuario lee saldo en app bancaria al cerrar |
| **Cálculo** | `bank_expected_closing_cop` = apertura + neto ledger de la cuenta banco del turno | `CashShiftLedgerService` |
| **Diferencia** | `bank_variance_cop` = cierre app − esperado | Si ≠ 0, nota obligatoria (igual que faltante en efectivo) |

**Wizard de cierre — estructura sugerida:**
- **Paso 2a — Arqueo efectivo:** solo `operating_openings` (conteo físico de billetes).
- **Paso 2b — Conciliación bancaria:** una card/fila con nombre de la cuenta banco, saldo esperado (solo lectura), input «Saldo según app bancaria», diferencia calculada.
- Si no hay cuenta banco en el turno (caso edge), omitir paso 2b.

**Reporte Z:** sección «Conciliación bancaria» con apertura, movimientos netos del día, esperado, saldo app al cierre y diferencia.

```mermaid
flowchart LR
  subgraph openDay [Apertura]
    BO[Seleccionar 1 cuenta banco]
    BOpen[Saldo apertura según app]
  end
  subgraph dayOps [Durante el día]
    AppMov[Movimientos shift_id en esa cuenta]
  end
  subgraph closeDay [Cierre]
    BExp[Esperado = apertura + ledger]
    BClose[Saldo cierre según app]
    BDiff[Conciliación: diferencia]
  end
  openDay --> dayOps --> closeDay
  BExp --> BDiff
  BClose --> BDiff
```

### Arqueo efectivo vs conciliación bancaria

| | Efectivo (cajas menores) | Banco (cuenta del turno) |
|--|--------------------------|---------------------------|
| **Apertura** | Fondo transferido desde caja mayor | Saldo snapshot según app bancaria |
| **Cierre** | Conteo físico de billetes | Saldo según app bancaria |
| **Esperado** | Apertura + movimientos ledger | Apertura + movimientos ledger |
| **Post-cierre** | Transfer automático contado → caja mayor | Solo registro de conciliación (sin transferencia) |

**Gap a cerrar en implementación del plan:**
- Filtrar wizard paso 2a para `operating_openings` únicamente.
- Añadir paso 2b o sección en paso 2 para conciliación banco.
- Persistir en `cash_shifts`: `bank_operating_account_id`, `bank_opening_balance_cop`, `bank_expected_closing_cop`, `bank_closing_balance_cop`, `bank_variance_cop` (o mapa `bank_reconciliation` análogo a `counted_closing`).
- `CashShiftReportComposer`: bloque conciliación separado de `arqueoRows` de efectivo.

```mermaid
flowchart TD
  subgraph sales [Ventas]
    SV[Efectivo] --> OnlyOpened[Solo operating_openings]
    SB[Banco] --> OnlyBank[Solo bank_operating_account_id]
  end
  subgraph outflows [Egresos]
    EV[Efectivo] --> MainOnly[Caja mayor]
    EB[Banco] --> OnlyBank2[Solo banco del turno]
  end
```

---

## Arquitectura objetivo

```mermaid
flowchart LR
  subgraph vault [Caja mayor]
    M[Compras / gastos egresos efectivo]
    M2[Recibe consolidado al cierre]
  end
  subgraph ops [Cajas menores]
    O1[Ayudante A]
    O2[Ayudante B]
  end
  subgraph bank [Banco del turno]
    B1[1 cuenta seleccionada]
    B2[Conciliación al cierre]
  end
  vault -->|Apertura: fondo| ops
  ops -->|Ventas efectivo| O1
  B1 -->|Ventas / pagos banco| B1
  ops -->|Cierre: transferir contado| vault
  B1 --> B2
```

### Reglas operativas propuestas

1. **Caja mayor (`is_caja_mayor`)**: única cuenta de **egresos en efectivo**; recibe consolidado al cierre desde las menores.
2. **Cajas operativas del turno** (`operating_openings`): ventas en efectivo solo en cuentas abiertas ese día.
3. **Cuenta banco del turno** (`bank_operating_account_id`): **una** cuenta bancaria activa seleccionada al abrir; todos los cobros y pagos con método banco usan solo esa cuenta.
4. **Apertura**: (a) transferir fondo caja mayor → caja(s) menor(es); (b) elegir cuenta banco + registrar saldo de apertura para conciliación.
5. **Cierre**: (a) arqueo físico de menores + transfer contado → mayor; (b) **conciliación bancaria** (saldo app vs esperado del ledger).

---

## Cambios técnicos por capa

### 1. Modelo de datos (`cash_shifts` + perfiles)

Archivos: [`cash_shift_model.dart`](lib/data/models/financial/cash_shift_model.dart), [`user_profile_model.dart`](lib/data/models/auth/user_profile_model.dart).

- Nuevo campo en turno: `operating_openings: { accountId: amountCop }` (cajas menores con fondo).
- Nuevo bloque banco en turno:
  - `bank_operating_account_id` (string)
  - `bank_opening_balance_cop` (int, snapshot apertura)
  - Al cierre: `bank_expected_closing_cop`, `bank_closing_balance_cop`, `bank_variance_cop` (o submapa `bank_reconciliation`)
- Opcional en `users/{assistantUid}`: `default_operating_cash_account_id`.
- Mantener `main_account_id` como hoy.

### 2. Servicio de apertura

Archivo: [`cash_shift_firestore_service.dart`](lib/data/services/financial/cash_shift_firestore_service.dart).

- En la misma transacción de `openShift`:
  - Validar fondos efectivo desde `main_account_id` → `operating_openings`.
  - Validar `bank_operating_account_id`: `AccountType.bank`, activa, del negocio.
  - Validar `bank_opening_balance_cop` ≥ 0 (snapshot; no debita/credita banco automáticamente salvo política explícita de alinear `current_balance`).
  - Crear `balance_transfers` mayor → menor(es) con `shift_id`.
  - Persistir `opening_balances` post-transferencia + datos de conciliación banco.

### 3. Reglas de enrutamiento de operaciones

Archivos clave: servicios de venta/compra/gasto (`sale_firestore_transaction_writes.dart`, compras, gastos), [`PaymentMethodAccountSelector`](lib/core/widgets/inputs/payment_method_account_selector.dart), [`AddPaymentSplitSheet`](lib/core/widgets/sheets/add_payment_split_sheet.dart).

- **Ventas efectivo**: solo `operating_openings` del turno.
- **Ventas banco**: solo `bank_operating_account_id` del turno (sin dropdown si es única; preselección fija).
- **Compras / gastos / … efectivo**: solo caja mayor.
- **Compras / gastos / … banco**: solo `bank_operating_account_id` del turno.
- Validación server-side en repositorios (no solo UI) para rechazar combinaciones inválidas; mensajes claros si se intenta cobrar en mayor o pagar en menor.

### 4. Ledger y cierre

Archivos: [`cash_shift_ledger_service.dart`](lib/data/services/financial/cash_shift_ledger_service.dart), [`close_cash_shift_wizard_controller.dart`](lib/modules/cash_shift/controllers/close_cash_shift_wizard_controller.dart), [`cash_shift_firestore_service.dart`](lib/data/services/financial/cash_shift_firestore_service.dart) `closeShift`.

- Wizard paso 2a: arqueo físico solo `operating_openings`.
- Wizard paso 2b: **conciliación bancaria** — esperado desde ledger vs saldo ingresado según app bancaria; nota si hay diferencia.
- `closeShift`: transferencias menor → mayor; persistir conciliación banco.

### 5. UI apertura / turno abierto

Archivos: [`sheet_open_sift_mobile.dart`](lib/modules/cash_shift/widgets/mobile/sheet_open_sift_mobile.dart), [`modal_open_shift_web.dart`](lib/modules/cash_shift/widgets/web/modal_open_shift_web.dart), pantallas open mobile/web.

- Reemplazar UI de apertura por:
  - Saldo caja mayor (solo lectura).
  - Selector caja(s) menor(es) + fondo a transferir.
  - **Selector de una cuenta bancaria** + campo «Saldo según app bancaria» (apertura conciliación).
- Pantalla turno abierto: mostrar cuenta banco del turno y saldo de apertura registrado.

### 6. Asignación ayudante → caja menor

Archivos: [`create_assistant_page.dart`](lib/modules/roles/pages/create_assistant_page.dart) o edición de ayudante; panel de cuentas.

- Dropdown de caja menor al crear/editar ayudante.
- Si el ayudante no tiene asignación, bloquear venta en efectivo con mensaje claro.

### 7. Documentación y tests

- Actualizar [`PROJECT_CONTEXT.md`](PROJECT_CONTEXT.md), [`docs/firestore_rules_cash_shifts.md`](docs/firestore_rules_cash_shifts.md), guía de uso.
- Tests: apertura con banco + conciliación cierre con/sin diferencia; venta banco rechazada si cuenta ≠ `bank_operating_account_id`.

---

## Fases sugeridas (orden de entrega)

**Fase 1 — Dominio y apertura**  
`operating_openings`, `bank_operating_account_id`, UI apertura (efectivo + banco), transfer mayor → menor.

**Fase 2 — Reglas de cobro/pago**  
Efectivo → menores del turno; banco → cuenta del turno; egresos efectivo → mayor.

**Fase 3 — Cierre efectivo + conciliación banco**  
Arqueo menores, transfer contado → mayor, paso conciliación banco (apertura / esperado / cierre app / diferencia).

**Fase 4 — UI/KPIs y Reporte Z**  
Pantallas open/closed, Reporte Z con bloques arqueo efectivo y conciliación bancaria.

**Fase 5 — Migración**  
Turnos abiertos: cerrar con flujo actual o migración documentada.

---

## Riesgos y decisiones pendientes (menores)

- **Turno único vs turno por ayudante:** hoy hay un turno por negocio; con varias cajas menores en el mismo turno, el dueño abre una vez y asigna fondos a N menores. No hace falta un turno por ayudante si todas comparten el mismo `shift_id`.
- **Caja mayor en arqueo de cierre:** con “transferir todo lo contado”, la mayor no se cuenta físicamente en el paso 2; solo se verifica saldo lógico post-transferencias (opcional paso informativo para el dueño).
- **Ventas mixtas efectivo+banco:** efectivo → menor del turno; banco → única cuenta banco del turno.
- **Saldo banco en `financial_accounts.current_balance` vs conciliación:** definir si el snapshot de apertura solo se guarda en `cash_shifts` o también alinea el saldo de la cuenta en el catálogo (recomendado: snapshot en turno; `current_balance` sigue viniendo de movimientos reales de la app).
