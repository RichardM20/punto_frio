# Roadmap: Modulo de Registrar Gastos Operativos

**Relacionado:** utilidad neta y KPIs del dashboard en [`ROADMAP_REPORTS_DASHBOARD.md`](ROADMAP_REPORTS_DASHBOARD.md). **Arquitectura:** capas y transacciones en [`ARCHITECTURE.md`](ARCHITECTURE.md).

**Ultima revision:** 4 de mayo de 2026.

---

## Estado de implementacion en el repo

- **Proveedores (registro de pagos / egresos):** **implementado.** Documento **`suppliers`**: `name`, `phone`, `email`, `user_id`, timestamps (sin saldo pendiente en el esquema actual). Subcolección **`balance_movements`**: solo **`movement_type` `payment`**; nota obligatoria; `financial_account_id` / `financial_account_name`; débito de **`financial_accounts.current_balance`** en la misma transacción. El enum conserva `new_debt` solo para lectura legacy en `fromString`. Servicio `OperationalExpenseFirestoreService.registerSupplierMovement`, repositorio, UI y bindings: [`ARCHITECTURE.md`](ARCHITECTURE.md), [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md). Tests: `test/supplier_payment_debits_account_fake_firestore_test.dart`, `test/create_supplier_controller_test.dart`.
- **Gasto operativo** (colección `operational_expenses` + decremento de cuenta): **Fase 1 implementada** — listado con filtro Día/Semana/Mes, alta con categoría y cuenta, entrada Inventario «Gastos»; `test/operational_expense_register_fake_firestore_test.dart`. Pendiente: anulación (`voided`), índice compuesto en consola si Firebase lo exige para la query listado.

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
| BR-G08 | **Roadmap original (no implementado):** saldo por pagar por proveedor (`outstanding_balance_cop`) y movimientos `new_debt` / `payment` con before/after. **Producto actual:** solo **pagos** con débito en cuenta; sin saldo pendiente en Firestore para proveedores. |
| BR-G09 | En **pago a proveedor** la nota (`note`) es **obligatoria** (servicio + UI). |
| BR-G10 | **No aplica** en el modelo actual (no hay saldo proveedor que pueda quedar negativo). |
| BR-G11 | **Cumplido (intención UX):** detalle proveedor alineado visualmente a fiados (hero, AppBar primaria, chips periodo como `DebtorDebtsPage`, bottom sheet registro). |
| BR-G12 | **Cumplido:** alta proveedor con confirmación previa tipo fiado, sin productos. |
| BR-G13 | Si la categoria del gasto es `other`, la UI habilita `other_category_note` (**opcional**). |
| BR-G14 | **Parcial:** se muestra **total de pagos del periodo** filtrado (Día/Semana/Mes); **no** hay «saldo pendiente actual» de proveedor porque no existe en datos. |
| BR-G15 | **Parcial:** listado de proveedores con acceso a detalle **sí**; **no** se muestra saldo adeudado global (no hay campo agregado). |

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

No se usa coleccion aparte `supplier_balances`. Bajo cada doc `suppliers/{supplierId}`:

| Campo (movimiento) | Tipo | Descripcion |
|-------|------|-------------|
| `movement_type` | string | Escritura nueva: solo `payment`. |
| `amount_cop` | int | Monto del pago (COP, > 0). |
| `note` | string | Obligatoria. |
| `financial_account_id` | string | Cuenta debitada. |
| `financial_account_name` | string | Denormalizado. |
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

### Flujo transaccional pago a proveedor (implementado)

Ver `OperationalExpenseFirestoreService.registerSupplierMovement`: validar proveedor y `user_id`, cuenta activa con saldo suficiente, `transaction.set` movimiento, `decrementAccountBalance` en la misma transaccion.

---

## Capas (implementacion)

| Capa | Entregables |
|------|-------------|
| **Model** | Gastos: `OperationalExpenseModel`, `OperationalExpenseCategory`, `RegisterOperationalExpenseParams`. Proveedores: `SupplierModel`, `SupplierBalanceMovementModel`, `RegisterSupplierMovementParams`, `CreateSupplierParams`. |
| **Service** | `OperationalExpenseFirestoreService`: `registerOperationalExpense`, `registerSupplierMovement`, `createSupplier`, lecturas/listados; opcional futuro `voidExpense` / anulación. |
| **Repository** | `OperationalExpenseRepository`: expone casos de uso a controllers. |
| **Controller** | Gastos: lista filtrada + alta. Proveedores: listado, alta, detalle + `registerMovement` → repositorio. Sin Firebase en controllers. |
| **UI** | Pantalla lista + FAB o entrada desde dashboard; formulario con selector de cuenta (reutilizar patrones de `payment_method_account_selector` / cuentas existentes), alta de proveedor con patron de "nueva deuda" sin productos, y detalle de proveedor con el mismo lenguaje visual de deuda/deudor. Debe incluir acceso desde pantalla de inventario con patron visual equivalente al acceso de deudas. |
| **Rutas / bindings** | Ruta nueva en `app_pages.dart`, binding en `bindings.dart` segun convencion del repo, y registro del acceso desde el menu/pantalla de inventario. |

**Prohibido:** usar Firestore directo desde el controller (norma del proyecto).

---

## UX / pantallas

1. **Lista de gastos:** cards o filas con fecha, categoria, descripcion, monto, cuenta; chips de filtro rapido **Dia / Semana / Mes**.
2. **Registrar gasto:** descripcion, monto (formato COP), selector de categoria, selector de cuenta, fecha (DatePicker si no es hoy). Si se elige `Otros`, mostrar campo opcional "Especificar otro".
3. **Detalle (opcional MVP+):** ver un gasto; boton anular si aplica politica BR-G07.
4. **Proveedor — registrar pago:** monto, **nota obligatoria**, cuenta de egreso; solo tipo `payment`.
5. **Historial de pagos:** lista por periodo (Día/Semana/Mes) con fecha, valor, nota y cuenta.
6. **Detalle de proveedor:** hero + total del periodo + chips + historial + CTA **Registrar pago** (sheet `RoundedDraggableSheetShell`).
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
- Pantalla registrar + lista con filtros fijos **Dia / Semana / Mes**.
- Tests: `flutter test` con `fake_cloud_firestore` para transaccion de registro (saldo decrementado, documento creado).

### Fase 2

- Anulacion controlada (`void`) con reversa de saldo.
- ~~**Proveedores:** ficha, listado, detalle, **solo pagos** con débito en cuenta, filtros periodo, tests Firestore.~~ **Hecho.**
- ~~Homologación visual chips periodo / detalle con patrón fiados donde aplica.~~ **Hecho.**
- **Evolutivo:** saldo por pagar por proveedor (`new_debt` + `outstanding_balance_cop`) quedó fuera del alcance actual; ver BR-G08.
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
