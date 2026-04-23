# Roadmap: Modulo de Registrar Gastos Operativos

**Relacionado:** utilidad neta y KPIs del dashboard en [`ROADMAP_REPORTS_DASHBOARD.md`](ROADMAP_REPORTS_DASHBOARD.md). **Arquitectura:** capas y transacciones en [`ARCHITECTURE.md`](ARCHITECTURE.md).

**Ultima revision:** 23 de abril de 2026.

---

## Objetivo

Permitir registrar **gastos que no son compra de mercancia** (servicios, transporte, mantenimiento, hielo/insumos, otros) con **fecha**, **categoria**, **monto** y **cuenta de la que sale el pago**, de forma que:

1. Se pueda calcular **Utilidad Neta = Utilidad Bruta − gastos del periodo** en el modulo de estadisticas.
2. El **saldo** de `financial_accounts` refleje el dinero realmente disponible despues del gasto (conciliacion con caja/banco).

---

## Alcance

### Incluye

- Alta de gasto con validaciones basicas.
- Listado y filtro por rango de fechas (alineado a presets del dashboard: Hoy, Ayer, Esta semana, Este mes, Mes anterior, y opcionalmente rango personalizado).
- Categorias predefinidas + posible "Otros".
- Descuento atomico del saldo de la cuenta elegida al guardar (misma transaccion Firestore que el documento del gasto).
- Lectura agregada por periodo para el dashboard (suma de montos).

### Fuera de alcance inicial (fases posteriores)

- Gastos recurrentes automaticos.
- Adjuntos (foto de factura).
- Multimoneda.
- Aprobacion por segundo usuario / roles.

---

## Reglas de negocio

| ID | Regla |
|----|--------|
| BR-G01 | Un gasto **no** modifica `stockUnits` ni costos de producto; **no** forma parte del CMV. |
| BR-G02 | El monto es entero en **COP**, positivo; la app guarda el egreso y resta ese valor de `current_balance` de la cuenta indicada. |
| BR-G03 | La cuenta debe existir, estar **activa** y pertenecer al `user_id` del usuario autenticado (mismo criterio que compras/ventas vía helpers de cuentas). |
| BR-G04 | Si el saldo de la cuenta es menor que el monto, **rechazar** el registro (evitar saldo negativo no explicitado). |
| BR-G05 | La **fecha contable** del gasto (para filtros y KPIs) puede ser distinta de `created_at`; por defecto "hoy" en zona horaria del dispositivo o regla unificada con ventas. |
| BR-G06 | Las **deudas/fiados** no se mezclan con gastos operativos: son flujos distintos. |
| BR-G07 | **Edicion:** MVP puede ser solo **alta + anulacion**; si se permite editar monto/fecha/cuenta, debe hacerse con **transaccion de compensacion** (reversion + nuevo documento) para auditoria. |

---

## Modelo de datos (Firestore)

### Coleccion sugerida: `operational_expenses`

Campos minimos por documento:

| Campo | Tipo | Descripcion |
|-------|------|-------------|
| `id` | string | Id del documento (redundante opcional si siempre es `doc.id`). |
| `user_id` | string | Dueno del gasto (Auth). |
| `description` | string | Texto libre breve (ej. "Recarga nevera 2"). |
| `amount_cop` | int | Monto del egreso en COP. |
| `category` | string | Clave estable: `utilities`, `transport`, `equipment_maintenance`, `supplies_disposable`, `other`. |
| `expense_date` | timestamp | Fecha para agregados por periodo. |
| `financial_account_id` | string | Cuenta debitada. |
| `financial_account_name` | string | Denormalizado para listas sin join (opcional pero util). |
| `created_at` | timestamp | Momento de registro en servidor. |
| `status` | string | `active` \| `voided` (si se implementa anulacion). |

Indices compuestos sugeridos (segun queries reales):

- `user_id` + `expense_date` (rango ascendente para listas y sumas).

---

## Logica transaccional (servicio)

Patron alineado a `PurchaseFirestoreService` / `FinancialFirestoreService`:

1. Abrir `FirebaseService.runTransaction`.
2. Leer cuenta por `financial_account_id`; validar existencia, `is_active`, ownership, saldo >= `amount_cop`.
3. Crear documento en `operational_expenses` con los campos anteriores.
4. Decrementar `current_balance` en la cuenta con `FieldValue.increment(-amount_cop)` y `updated_at` server timestamp (reutilizar o extender `FinancialAccountTransactionHelpers` si aplica).

Orden de lecturas/escrituras: respetar limites de Firestore (mismas buenas practicas que en compras).

---

## Capas (implementacion)

| Capa | Entregables |
|------|-------------|
| **Model** | `OperationalExpenseModel`, `OperationalExpenseCategory` (enum o strings constantes), params tipo `RegisterOperationalExpenseParams`. |
| **Service** | `OperationalExpenseFirestoreService`: `registerExpense`, opcional `voidExpense` (reversion de saldo + marca `voided`). |
| **Repository** | `OperationalExpenseRepository`: expone casos de uso a controllers. |
| **Controller** | Formulario (validacion), lista filtrada, estado de carga/errores GetX. |
| **UI** | Pantalla lista + FAB o entrada desde dashboard; formulario con selector de cuenta (reutilizar patrones de `payment_method_account_selector` / cuentas existentes). |
| **Rutas / bindings** | Ruta nueva en `app_pages.dart`, binding en `bindings.dart` segun convencion del repo. |

**Prohibido:** usar Firestore directo desde el controller (norma del proyecto).

---

## UX / pantallas

1. **Lista de gastos:** cards o filas con fecha, categoria, descripcion, monto, cuenta; chips de filtro rapido (Hoy, Esta semana, …).
2. **Registrar gasto:** descripcion, monto (formato COP), selector de categoria, selector de cuenta, fecha (DatePicker si no es hoy).
3. **Detalle (opcional MVP+):** ver un gasto; boton anular si aplica politica BR-G07.

Mensajes de error claros: saldo insuficiente, cuenta inactiva, monto invalido.

---

## Integracion con dashboard de estadisticas

- Query: suma de `amount_cop` donde `user_id == uid`, `expense_date` en `[start, end]`, `status == active` (o sin voided).
- **Utilidad neta** del periodo: `gross_profit_period - total_operational_expenses_period` (definicion en roadmap de reportes).

No duplicar logica de periodos: compartir utilidad de rangos de fechas (core o helper) entre modulo de gastos y modulo de KPIs cuando existan ambos.

---

## Fases sugeridas

### Fase 1 — MVP

- Coleccion + modelo + servicio transaccional + repositorio.
- Pantalla registrar + lista con filtros preset basicos.
- Tests: `flutter test` con `fake_cloud_firestore` para transaccion de registro (saldo decrementado, documento creado).

### Fase 2

- Anulacion controlada (`void`) con reversa de saldo.
- Categoria "Otros" con nota obligatoria si se desea trazabilidad.
- Enlace desde el dashboard de inteligencia financiera ("Ver gastos del periodo").

### Fase 3 (opcional)

- Export CSV del periodo.
- Grafico simple por categoria en el dashboard.

---

## Cierre de modulo (checklist)

Al terminar implementacion de Fase 1 como minimo:

- [ ] `flutter test` verde en tests nuevos del servicio/repo.
- [ ] Actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) (alcance, entrada de menu si aplica).
- [ ] Documentar coleccion y campos en comentarios `///` del servicio/modelo.

---

## Referencias de codigo existente

- Debito de cuenta en compras: `PurchaseFirestoreService`, `FinancialAccountTransactionHelpers.decrementAccountBalance`.
- Cuentas y tipos: `FinancialAccountModel`, `financial_firestore_service.dart`.
- Selector de cuenta en flujos comerciales: `lib/core/widgets/payment_method_account_selector.dart` (evaluar reutilizacion para "cuenta origen del pago").
