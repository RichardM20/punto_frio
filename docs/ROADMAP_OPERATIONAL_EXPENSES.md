# Roadmap: Modulo de Registrar Gastos Operativos

**Relacionado:** utilidad neta y KPIs del dashboard en [`ROADMAP_REPORTS_DASHBOARD.md`](ROADMAP_REPORTS_DASHBOARD.md). **Arquitectura:** capas y transacciones en [`ARCHITECTURE.md`](ARCHITECTURE.md).

**Ultima revision:** 27 de abril de 2026.

---

## Estado de implementacion en el repo

- **Proveedores (cuentas por pagar):** **implementado.** La guia original mencionaba una coleccion aparte `supplier_balances`; en codigo el saldo vive en el documento de **`suppliers`** (`outstanding_balance_cop`). Historial en subcoleccion **`balance_movements`** con `movement_type` `new_debt` / `payment`, **nota obligatoria**, `balance_before_cop` / `balance_after_cop`. Servicio `OperationalExpenseFirestoreService`, repositorio `OperationalExpenseRepository`, pantallas y bindings descritos en [`ARCHITECTURE.md`](ARCHITECTURE.md) y [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md). Constantes: `collectionNameSuppliers`, `collectionNameSupplierBalanceMovements` en `firebase_service.dart` (respetan prefijo `pruebas_` solo en flavor `developer`; ver [`FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md)).
- **Gasto operativo** (documento en `operational_expenses` + decremento de `financial_accounts`): **pendiente** (sin pantalla de alta/lista de gastos en el modulo todavia).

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
| BR-G08 | Cada proveedor puede tener `outstanding_balance_cop` (saldo por pagar) y ese saldo se modifica con dos movimientos: **nuevo saldo a deber** (incrementa) y **abono** (disminuye). |
| BR-G09 | Al registrar **nuevo saldo a deber** o **abono** es **obligatoria** una nota (`note`) que explique el motivo del movimiento; no se permite guardar en blanco. |
| BR-G10 | Un abono no puede dejar el saldo del proveedor en negativo; si el abono es mayor al saldo actual, rechazar registro o exigir ajuste del valor. |
| BR-G11 | El **detalle de proveedor** debe reutilizar el mismo patron de diseno/estructura UX del detalle de **deuda/deudor** para mantener consistencia visual y de interaccion. |
| BR-G12 | El alta de un nuevo proveedor debe seguir el mismo lineamiento de formulario/flujo de **nueva deuda**, pero sin agregar productos (solo datos del proveedor y saldo inicial si aplica). |
| BR-G13 | Si la categoria del gasto es `other`, la UI debe habilitar un campo adicional `other_category_note` para especificar el tipo de gasto; este campo es **opcional**. |
| BR-G14 | En detalle de proveedor, al aplicar filtros `Dia/Semana/Mes`, se deben mostrar simultaneamente: (a) `saldo pendiente actual` (global, no depende del filtro) y (b) `total del periodo filtrado` (si depende del filtro). |
| BR-G15 | Debe existir una pantalla de **listado de proveedores del usuario** con acceso al detalle de cada proveedor y visualizacion del **saldo total adeudado** (sumatoria global). |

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

### Proveedores y saldo pendiente: `supplier_balances` + historial

Para soportar cuentas por pagar a proveedores dentro de este modulo:

#### 1) Estado actual por proveedor: `supplier_balances`

| Campo | Tipo | Descripcion |
|-------|------|-------------|
| `supplier_id` | string | Referencia al proveedor. |
| `supplier_name` | string | Nombre denormalizado para listas. |
| `user_id` | string | Dueno del registro. |
| `outstanding_balance_cop` | int | Saldo total pendiente por pagar. |
| `updated_at` | timestamp | Ultima modificacion del saldo. |

#### 2) Historial de movimientos de saldo: `supplier_balance_movements`

| Campo | Tipo | Descripcion |
|-------|------|-------------|
| `id` | string | Id del documento (opcional redundante). |
| `user_id` | string | Dueno del movimiento. |
| `supplier_id` | string | Proveedor afectado. |
| `supplier_name` | string | Denormalizado para consulta rapida. |
| `movement_type` | string | `new_debt` \| `payment` (nuevo saldo a deber o abono). |
| `amount_cop` | int | Valor del movimiento en COP, siempre positivo. |
| `note` | string | Nota obligatoria explicando el movimiento. |
| `balance_before_cop` | int | Saldo previo del proveedor. |
| `balance_after_cop` | int | Saldo resultante tras aplicar movimiento. |
| `movement_date` | timestamp | Fecha contable del movimiento. |
| `created_at` | timestamp | Fecha de registro en servidor. |

Indices compuestos sugeridos:

- `user_id` + `supplier_id` + `movement_date`.
- `user_id` + `movement_type` + `movement_date` (si hay filtros por tipo).

---

## Logica transaccional (servicio)

Patron alineado a `PurchaseFirestoreService` / `FinancialFirestoreService`:

1. Abrir `FirebaseService.runTransaction`.
2. Leer cuenta por `financial_account_id`; validar existencia, `is_active`, ownership, saldo >= `amount_cop`.
3. Crear documento en `operational_expenses` con los campos anteriores.
4. Decrementar `current_balance` en la cuenta con `FieldValue.increment(-amount_cop)` y `updated_at` server timestamp (reutilizar o extender `FinancialAccountTransactionHelpers` si aplica).

Orden de lecturas/escrituras: respetar limites de Firestore (mismas buenas practicas que en compras).

### Flujo transaccional para saldo pendiente por proveedor

Patron recomendado:

1. Abrir `FirebaseService.runTransaction`.
2. Leer documento de `supplier_balances` por `supplier_id` y validar ownership (`user_id`).
3. Calcular `balance_before_cop` y `balance_after_cop` segun el tipo:
   - `new_debt`: `after = before + amount_cop`.
   - `payment`: `after = before - amount_cop` (rechazar si `after < 0`).
4. Validar `note` no vacia para ambos tipos.
5. Actualizar/crear `supplier_balances` con `outstanding_balance_cop = balance_after_cop`.
6. Crear documento en `supplier_balance_movements` con snapshot before/after y nota obligatoria.

---

## Capas (implementacion)

| Capa | Entregables |
|------|-------------|
| **Model** | `OperationalExpenseModel`, `OperationalExpenseCategory` (enum o strings constantes), params tipo `RegisterOperationalExpenseParams`. |
| **Service** | `OperationalExpenseFirestoreService`: `registerExpense`, opcional `voidExpense` (reversion de saldo + marca `voided`). |
| **Repository** | `OperationalExpenseRepository`: expone casos de uso a controllers. |
| **Controller** | Formulario (validacion), lista filtrada, estado de carga/errores GetX, casos de uso para `addSupplierDebt` / `registerSupplierPayment`, y adaptador de estado para detalle de proveedor homologado a deuda/deudor. |
| **UI** | Pantalla lista + FAB o entrada desde dashboard; formulario con selector de cuenta (reutilizar patrones de `payment_method_account_selector` / cuentas existentes), alta de proveedor con patron de "nueva deuda" sin productos, y detalle de proveedor con el mismo lenguaje visual de deuda/deudor. Debe incluir acceso desde pantalla de inventario con patron visual equivalente al acceso de deudas. |
| **Rutas / bindings** | Ruta nueva en `app_pages.dart`, binding en `bindings.dart` segun convencion del repo, y registro del acceso desde el menu/pantalla de inventario. |

**Prohibido:** usar Firestore directo desde el controller (norma del proyecto).

---

## UX / pantallas

1. **Lista de gastos:** cards o filas con fecha, categoria, descripcion, monto, cuenta; chips de filtro rapido **Dia / Semana / Mes**.
2. **Registrar gasto:** descripcion, monto (formato COP), selector de categoria, selector de cuenta, fecha (DatePicker si no es hoy). Si se elige `Otros`, mostrar campo opcional "Especificar otro".
3. **Detalle (opcional MVP+):** ver un gasto; boton anular si aplica politica BR-G07.
4. **Proveedor - registrar movimiento de saldo:** formulario con proveedor, tipo (`Nuevo saldo a deber` / `Abono`), valor, fecha y **nota obligatoria**.
5. **Historial de abonos de proveedor:** lista filtrable de movimientos `payment` con fecha, valor y nota.
6. **Historial de nuevos saldos a deber:** lista filtrable de movimientos `new_debt` con fecha, valor y nota.
7. **Detalle de proveedor:** debe replicar layout, jerarquia de informacion y acciones principales del detalle de deuda/deudor (encabezado de saldo, CTA primario, historial).
8. **Nuevo proveedor:** mismo flujo visual de "nueva deuda" (campos, validaciones y confirmacion), excluyendo cualquier seleccion de productos.
9. **Listado de proveedores:** pantalla con proveedores del usuario, saldo pendiente por proveedor, **saldo total adeudado** (sumatoria de todos) y acceso al detalle.
10. **Totales en historiales filtrados:** en cada vista filtrada por `Dia/Semana/Mes` mostrar `Saldo pendiente actual` del proveedor y `Total del periodo` de la vista (abonos o nuevas deudas).

Mensajes de error claros: saldo insuficiente, cuenta inactiva, monto invalido.
Para movimientos de proveedor: nota obligatoria, abono mayor al saldo pendiente, proveedor no valido.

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
- ~~Gestion de saldo por proveedor: nuevo saldo a deber + abono con nota obligatoria.~~ **Hecho** (proveedores + movimientos + UI).
- ~~Historiales separados: abonos y nuevos saldos a deber.~~ **Hecho** (filtros por tipo y periodo en detalle).
- ~~Homologacion visual/UX de proveedor con modulo de deuda/deudor.~~ **Hecho** (hero + AppBar primario, confirmacion en alta, bottom sheet alineado a fiados, barra de acciones inferior, totales periodo + saldo actual).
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
- [ ] Validar con tests transaccionales (`fake_cloud_firestore`) que el historial de proveedor guarda `note`, `balance_before_cop` y `balance_after_cop`.

---

## Referencias de codigo existente

- Debito de cuenta en compras: `PurchaseFirestoreService`, `FinancialAccountTransactionHelpers.decrementAccountBalance`.
- Cuentas y tipos: `FinancialAccountModel`, `financial_firestore_service.dart`.
- Selector de cuenta en flujos comerciales: `lib/core/widgets/payment_method_account_selector.dart` (evaluar reutilizacion para "cuenta origen del pago").
