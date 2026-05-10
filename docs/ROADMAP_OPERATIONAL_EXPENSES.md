# Roadmap: Modulo de Registrar Gastos Operativos

**Relacionado:** utilidad neta y KPIs del dashboard en [`ROADMAP_REPORTS_DASHBOARD.md`](ROADMAP_REPORTS_DASHBOARD.md). **Arquitectura:** capas y transacciones en [`ARCHITECTURE.md`](ARCHITECTURE.md).

**Ultima revision:** 7 de mayo de 2026.

---

## Estado de implementacion en el repo

- **Proveedores (pagos, deuda reconocida y egreso en cuenta):** **implementado.** Documento **`suppliers`**: `name`, `phone`, `email`, `user_id`, **`outstanding_debt_cop`**, timestamps. Subcolección **`balance_movements`**: **`payment`** y **`new_debt`**; nota obligatoria; cuenta persistida solo en **`payment`**; débito de **`financial_accounts.current_balance`** solo al **pagar**; **`new_debt`** solo incrementa `outstanding_debt_cop`. Servicio `OperationalExpenseFirestoreService.registerSupplierMovement`, repositorio, UI y bindings: [`ARCHITECTURE.md`](ARCHITECTURE.md), [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md). Tests: `test/supplier_payment_debits_account_fake_firestore_test.dart`, `test/create_supplier_controller_test.dart`.
- **Gasto operativo** (colección `operational_expenses` + decremento de cuenta): **Fase 1 implementada** — listado con filtro Día/Semana/Mes (`PeriodSelector`), alta en **bottom sheet** (`openRegisterOperationalExpenseSheet`), categoría y cuenta, entrada Inventario «Gastos»; `test/operational_expense_register_fake_firestore_test.dart`. **No hay ruta pantalla completa** de alta (`OPERATIONAL_EXPENSE_REGISTER` retirada).

---

## Pendiente — desarrollo futuro

Items acordados para fases posteriores (no bloquean el MVP actual). Detalle también en **Fase 2 / Fase 3** y BR-G07.

| Area | Pendiente |
|------|-----------|
| **Gastos — anulación** | Marcar documento `status: voided` + **reversa transaccional** del saldo en cuenta; filtrar anulados en listados/agregados; UI «Anular» (detalle o listado). |
| **Gastos — edición (BR-G07)** | Si se permite editar monto/fecha/cuenta: solo con **compensación** (reversión + nuevo doc) para auditoría. |
| **Gastos — UX** | Pantalla o sheet de **detalle** de un gasto (solo lectura hasta tener anulación). |
| **Firestore** | **Índice compuesto** en consola si la query `getOperationalExpenses` (`user_id`, `status`, `expense_date`) u otras lo exigen. |
| **Proveedores — listado (BR-G15)** | Opcional: mostrar **por pagar** en cada fila del listado (hoy solo en detalle). |
| **Proveedores — evolutivo** | Anulación o edición compensada de **movimientos** (`balance_movements`). |
| **Dashboard / KPIs** | Suma de gastos por periodo y **utilidad neta** (`ROADMAP_REPORTS_DASHBOARD.md`); enlace «Ver gastos del periodo». |
| **Fase 3** | Export CSV por periodo; gráfico simple por categoría. |
| **Fuera de alcance** | Gastos recurrentes, adjuntos, multimoneda, aprobación dual (ver sección *Alcance*). |

---

## Objetivo

Permitir registrar **gastos que no son compra de mercancia** (servicios, transporte, mantenimiento, hielo/insumos, otros) con **fecha**, **categoria**, **monto** y **cuenta de la que sale el pago**, de forma que:

1. Se pueda calcular **Utilidad Neta = Utilidad Bruta − gastos del periodo** en el modulo de estadisticas.
2. El **saldo** de `financial_accounts` refleje el dinero realmente disponible despues del gasto (conciliacion con caja/banco).

---

## Alcance

### Incluye

- Alta de gasto con validaciones basicas.
- Listado y filtro por periodos fijos: **Dia, Semana y Mes** (solo estos 3 filtros).
- Categorias predefinidas + posible "Otros".
- Descuento atomico del saldo de la cuenta elegida al guardar (misma transaccion Firestore que el documento del gasto).
- Lectura agregada por periodo para el dashboard (suma de montos).
- Entrada al modulo desde la **pantalla de inventario**, como opcion visible del menu/lista al mismo nivel que la opcion de **deudas**.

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
| BR-G08 | **Proveedor:** `outstanding_debt_cop` en el doc `suppliers`; **`new_debt`** lo incrementa **sin** débito en cuenta; **`payment`** lo decrementa (mínimo 0) y debita la cuenta en la misma transacción. |
| BR-G09 | En **pago** y **alta de deuda** la nota (`note`) es **obligatoria** (servicio + UI). |
| BR-G10 | `outstanding_debt_cop` no es negativo; un pago mayor a la deuda deja el saldo proveedor en 0 (no hay «crédito a favor» del negocio en este campo). |
| BR-G11 | **Cumplido (intención UX):** detalle proveedor alineado a fiados (hero, `PeriodSelector` en core, bottom sheets de registro). |
| BR-G12 | **Cumplido:** alta proveedor con confirmación previa tipo fiado, sin productos. |
| BR-G13 | Si la categoria del gasto es `other`, la UI habilita `other_category_note` (**opcional**). |
| BR-G14 | **Cumplido:** detalle proveedor muestra **por pagar** (`outstanding_debt_cop`) y **total de pagos del periodo** filtrado (Día/Semana/Mes). |
| BR-G15 | **Parcial:** listado de proveedores con acceso a detalle **sí**; **no** se muestra saldo adeudado global en el listado (solo en detalle por proveedor). |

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
| `other_category_note` | string? | Texto opcional cuando `category == other` para detallar el gasto. |
| `expense_date` | timestamp | Fecha para agregados por periodo. |
| `financial_account_id` | string | Cuenta debitada. |
| `financial_account_name` | string | Denormalizado para listas sin join (opcional pero util). |
| `created_at` | timestamp | Momento de registro en servidor. |
| `status` | string | `active` \| `voided` (si se implementa anulacion). |

Indices compuestos sugeridos (segun queries reales):

- `user_id` + `expense_date` (rango ascendente para listas y sumas).

### Proveedores (implementado): `suppliers` + subcoleccion `balance_movements`

No se usa coleccion aparte `supplier_balances`. Bajo cada doc `suppliers/{supplierId}` la ficha incluye **`outstanding_debt_cop`** (int, saldo reconocido por pagar al proveedor, actualizado en la misma transacción que cada movimiento).

| Campo (movimiento) | Tipo | Descripcion |
|-------|------|-------------|
| `movement_type` | string | `payment` \| `new_debt`. |
| `amount_cop` | int | Monto en COP (> 0); en `new_debt` es el monto de la obligación registrada. |
| `note` | string | Obligatoria. |
| `financial_account_id` | string | Solo `payment`: cuenta debitada. En `new_debt` vacío. |
| `financial_account_name` | string | Denormalizado; vacío en `new_debt`. |
| `movement_date` | timestamp | Fecha contable. |
| `created_at` | timestamp | Servidor. |

Indices: segun queries en `getSupplierMovements` (`movement_type` + rango `movement_date`); crear en consola si Firebase lo solicita.

---

## Logica transaccional (servicio)

Patron alineado a `PurchaseFirestoreService` / `FinancialFirestoreService`:

1. Abrir `FirebaseService.runTransaction`.
2. Leer cuenta por `financial_account_id`; validar existencia, `is_active`, ownership, saldo >= `amount_cop`.
3. Crear documento en `operational_expenses` con los campos anteriores.
4. Decrementar `current_balance` en la cuenta con `FieldValue.increment(-amount_cop)` y `updated_at` server timestamp (reutilizar o extender `FinancialAccountTransactionHelpers` si aplica).

Orden de lecturas/escrituras: respetar limites de Firestore (mismas buenas practicas que en compras).

### Flujo transaccional movimientos de proveedor (implementado)

Ver `OperationalExpenseFirestoreService.registerSupplierMovement`: validar proveedor y `user_id`, `transaction.set` movimiento y `transaction.update` de `outstanding_debt_cop`. Si es **pago**: validar cuenta con saldo suficiente y `decrementAccountBalance` en la misma transacción.

---

## Capas (implementacion)

| Capa | Entregables |
|------|-------------|
| **Model** | Gastos: `OperationalExpenseModel`, `OperationalExpenseCategory`, `RegisterOperationalExpenseParams`. Proveedores: `SupplierModel`, `SupplierBalanceMovementModel`, `RegisterSupplierMovementParams`, `CreateSupplierParams`. |
| **Service** | `OperationalExpenseFirestoreService`: `registerOperationalExpense`, `registerSupplierMovement`, `createSupplier`, lecturas/listados; opcional futuro `voidExpense` / anulación. |
| **Repository** | `OperationalExpenseRepository`: expone casos de uso a controllers. |
| **Controller** | Gastos: lista filtrada + alta. Proveedores: listado, alta, detalle + `registerMovement` → repositorio. Sin Firebase en controllers. |
| **UI** | Lista de gastos + FAB que abre **bottom sheet** de alta; formulario con selector de cuenta (dropdown de cuentas activas), alta de proveedor con confirmación, detalle proveedor con hojas `RoundedDraggableSheetShell`. Acceso desde **Inventario** (quick actions). |
| **Rutas / bindings** | `Routes.OPERATIONAL_EXPENSES` + bindings; **sin** ruta dedicada al alta — `openRegisterOperationalExpenseSheet` + `RegisterOperationalExpenseBinding` inyectados al abrir el sheet. |

**Prohibido:** usar Firestore directo desde el controller (norma del proyecto).

---

## UX / pantallas

1. **Lista de gastos:** cards o filas con fecha, categoria, descripcion, monto, cuenta; chips de filtro rapido **Dia / Semana / Mes**.
2. **Registrar gasto:** hoja inferior (`openRegisterOperationalExpenseSheet`): descripcion, monto (COP), categoría, cuenta, fecha. Si se elige `Otros`, campo opcional «Especificar otro».
3. **Detalle (opcional MVP+):** ver un gasto; boton anular si aplica politica BR-G07.
4. **Proveedor — registrar pago:** monto, **nota obligatoria**, cuenta de egreso; solo tipo `payment`.
5. **Historial de pagos:** lista por periodo (Día/Semana/Mes) con fecha, valor, nota y cuenta.
6. **Detalle de proveedor:** hero + total del periodo + `PeriodSelector` + historial + CTA **Agregar deuda** / **Registrar pago** (sheets).
7. **Nuevo proveedor:** confirmación previa; nombre, teléfono, email.
8. **Listado de proveedores:** acceso a detalle (sin columna de saldo adeudado en el modelo actual).

Mensajes de error claros: saldo insuficiente en cuenta, cuenta inactiva, monto inválido, nota vacía, proveedor no válido.

---

## Integracion con dashboard de estadisticas

- Query: suma de `amount_cop` donde `user_id == uid`, `expense_date` en `[start, end]`, `status == active` (o sin voided).
- **Utilidad neta** del periodo: `gross_profit_period - total_operational_expenses_period` (definicion en roadmap de reportes).

No duplicar logica de periodos: compartir utilidad de rangos de fechas (core o helper) entre modulo de gastos y modulo de KPIs cuando existan ambos.

---

## Fases sugeridas

### Fase 1 — MVP

- Coleccion + modelo + servicio transaccional + repositorio.
- Lista con filtros **Dia / Semana / Mes** + alta en **bottom sheet** (equivalente a pantalla registrar).
- Tests: `flutter test` con `fake_cloud_firestore` para transaccion de registro (saldo decrementado, documento creado).

### Fase 2

- Anulacion controlada (`void`) con reversa de saldo.
- ~~**Proveedores:** ficha, listado, detalle, **solo pagos** con débito en cuenta, filtros periodo, tests Firestore.~~ **Hecho.**
- ~~Homologación visual chips periodo / detalle con patrón fiados donde aplica.~~ **Hecho.**
- **Evolutivo:** anulación/edición de movimientos de proveedor; otros reportes agregados.
- Enlace desde el dashboard de inteligencia financiera ("Ver gastos del periodo").

### Fase 3 (opcional)

- Export CSV del periodo.
- Grafico simple por categoria en el dashboard.

---

## Cierre de modulo (checklist)

Al terminar implementacion de Fase 1 como minimo:

- [x] `flutter test` verde en tests nuevos del servicio/repo (`operational_expense_register_fake_firestore_test`, `supplier_payment_debits_account_fake_firestore_test`, `create_supplier_controller_test`).
- [x] Actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) y este roadmap.
- [x] Documentar coleccion y campos en comentarios `///` del servicio (`OperationalExpenseFirestoreService`).
- [x] Tests transaccionales proveedor: movimiento con `note`, cuenta, monto; débito en `financial_accounts`; sin campos legacy de saldo proveedor en escritura nueva.

---

## Referencias de codigo existente

- Debito de cuenta en compras: `PurchaseFirestoreService`, `FinancialAccountTransactionHelpers.decrementAccountBalance`.
- Cuentas y tipos: `FinancialAccountModel`, `financial_firestore_service.dart`.
- Selector de cuenta en flujos comerciales: `lib/core/widgets/payment_method_account_selector.dart` (evaluar reutilizacion para "cuenta origen del pago").
