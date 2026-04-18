# Roadmap — modulo de deudores (fiados)

**Objetivo:** implementar el flujo completo de fiado: crear deudor, registrar deuda con productos y precio pactado, descontar inventario al confirmar la deuda, registrar abonos por cuenta financiera y convertir automaticamente la deuda en venta cuando se salde al 100%.

**Base funcional:** [`docs/REQUERIMIENTOS_DEUDAD.md`](REQUERIMIENTOS_DEUDAD.md)

**Normativa tecnica obligatoria:** [`docs/ARCHITECTURE.md`](ARCHITECTURE.md) y [`.cursor/rules/flutter-architecture.mdc`](../.cursor/rules/flutter-architecture.mdc)

---

## 1. Alcance funcional (MVP)

| Aspecto | Decision |
|--------|----------|
| Deudor | CRUD basico (crear/listar/editar; eliminar opcional) con `name`, `phone`, `user_id`. |
| Deuda | Crear deuda con lineas de producto fiado y precio pactado por linea. |
| Inventario | Descuento inmediato de `stockUnits` al crear la deuda. |
| Abonos | Registrar pago parcial/total con metodo y cuenta financiera destino. |
| Cierre | Si `remaining_amount == 0`, cerrar deuda y crear documento en `sales` con lineas fiadas y pagos acumulados. |
| Historial | Ver detalle de deuda: lineas, abonos, estado, fecha creacion/cierre y venta asociada. |

**Ya en código (MVP funcional + refactor transversal):**
- Constantes Firestore `debtors`, `debts`, `lines`, `payments` y modelos/DTOs en `lib/data/models/`.
- `DebtFirestoreService`: `createDebtor`, `watchDebtors`, `watchDebts`, `createDebt` (stock + deuda), `registerDebtPayment` (cuenta + cierre + venta ledger en una transacción; **lecturas antes de escrituras**), `getDebtMap`, `getDebtLines`, `getDebtPayments`.
- `DebtRepository` tipado; `DebtsController`, `CreateDebtController`, `DebtDetailController`.
- UI: pestaña **Deudores** en el home, `DebtsPage`, `CreateDebtPage`, `DebtDetailPage`; rutas `Routes.DEBT_CREATE`, `Routes.DEBT_DETAIL` / `Routes.debtDetailPath`; bindings `CreateDebtBinding`, `DebtDetailBinding`, `_ensureDebtDependencies`.
- Helpers compartidos y `recordSaleLedgerOnly`: [`docs/REFACTOR_TRANSACCIONES_CUENTAS_Y_VENTAS.md`](REFACTOR_TRANSACCIONES_CUENTAS_Y_VENTAS.md) §8.
- Test: `test/debt_flow_fake_firestore_test.dart`.

**Pendiente típico de despliegue:** reglas e índices Firestore para las colecciones nuevas (y query `payments` por `created_at` si la consola lo exige). Fase 5 del roadmap (pulido UX, filtros avanzados, edición de deudor, etc.) sigue abierta.

---

## 2. Arquitectura y capas (obligatorio)

Flujo: **Controller -> Repository -> Service -> Firestore**

**Refactor transversal (cuentas, stock, shape de `sales`):** antes de duplicar validaciones de `financial_accounts` o la escritura de ventas, seguir la guía [`docs/REFACTOR_TRANSACCIONES_CUENTAS_Y_VENTAS.md`](REFACTOR_TRANSACCIONES_CUENTAS_Y_VENTAS.md) (helpers compartidos y venta sin segundo descuento de inventario).

### 2.1 Modelos (`lib/data/models/`)
- `DebtorModel` (deudor).
- `DebtModel` (cabecera de deuda).
- `DebtLineModel` (linea de producto fiado con precio pactado).
- `DebtPaymentModel` (abonos de la deuda).
- `CreateDebtParams` (DTO para crear deuda).
- `RegisterDebtPaymentParams` (DTO para registrar abono).

Todos los modelos deben implementar `fromMap`/`fromFirestore` segun uso y documentar metodos publicos con `///`.

### 2.2 Service (`lib/data/services/`)
- `DebtFirestoreService` (recomendado) para:
  - crear deuda + descontar stock (transaccion atomica);
  - registrar abono + acreditar cuenta financiera (transaccion atomica);
  - cerrar deuda + crear venta consolidada (transaccion atomica o flujo seguro en una transaccion principal);
  - lecturas (`getDebts`, `getDebtDetails`, `getDebtPayments`, etc.).

### 2.3 Repository (`lib/data/repositories/`)
- `DebtRepository` expone contratos tipados para UI.
- Orquesta modelos y evita que la UI reciba mapas crudos.

### 2.4 Controllers (`lib/modules/debts/controllers/`)
- `DebtsController` (listado/filtros/estado).
- `CreateDebtController` (carrito fiado y confirmacion).
- `DebtDetailController` (detalle + abonos + cierre).

Sin Firebase directo en controllers.

### 2.5 UI modulo (`lib/modules/debts/`)
- `pages/`: listado, crear deuda, detalle deuda.
- `widgets/`: formulario de deudor, lineas fiadas, tarjeta deuda, lista de abonos, resumen.
- Reusar `core/widgets` y `core/utils` antes de crear componentes nuevos.

---

## 2.6 Detalle UI/UX del modulo (obligatorio)

### A. Pagina listado de deudores (`DebtsPage`)
Objetivo: visualizar rapidamente quien debe, cuanto debe y entrar al detalle.

**Estructura recomendada:**
- AppBar con titulo `Deudores` y accion `Nuevo fiado`.
- Barra superior con:
  - busqueda por nombre/telefono;
  - filtro por estado (`Con saldo`, `Pagados`, `Todos`).
- Lista principal con `DebtorDebtCard` (una tarjeta por deudor).

**Contenido de cada tarjeta (`DebtorDebtCard`):**
- nombre del deudor y telefono (si existe);
- total adeudado (`remaining_amount_cop.toCOP`) como dato principal;
- chips de estado (`Con saldo` / `Pagado`);
- metadatos rapidos: numero de deudas abiertas, fecha de ultimo abono;
- acciones rapidas:
  - `Ver detalle`;
  - `Registrar abono` (si tiene saldo);
  - `Nuevo fiado` (atajo para deuda nueva del mismo deudor).

**Estados UX obligatorios:**
- loading inicial (skeleton o indicador);
- vacio sin datos (`No hay deudores registrados`);
- vacio por filtro/busqueda (`Sin resultados`);
- error de carga con reintento (`CustomSnackbar` + boton `Reintentar`).

### B. Pagina detalle de deudor/deuda (`DebtDetailPage`)
Objetivo: ver deuda vigente, productos fiados, resumen de pagos y registrar abonos.

**Estructura recomendada (scroll unico):**
1. **Header resumen deuda**
   - nombre deudor, estado, fecha de creacion;
   - `total`, `abonado`, `pendiente` (todos en `.toCOP`);
   - referencia de venta (`sale_id`) cuando este pagada.
2. **Seccion productos fiados**
   - lista `DebtLineCard` con:
     - producto;
     - presentacion/temperatura;
     - cantidad;
     - precio pactado unitario;
     - subtotal de linea.
   - resumen de lineas (cantidad de items y total pactado).
3. **Seccion acciones**
   - `PrimaryButton` -> `Registrar abono` (solo si saldo > 0);
   - `OutlinedPrimaryButton` -> `Agregar nuevo fiado` (si negocio lo permite).

### C. UI historial de abonos (dentro de `DebtDetailPage`)
Objetivo: trazabilidad completa de como se fue pagando la deuda.

**Bloque `DebtPaymentsHistorySection`:**
- titulo `Historial de abonos`.
- lista descendente por fecha (`created_at desc`).
- cada item (`DebtPaymentCard`) muestra:
  - monto abonado (`amount_cop.toCOP`);
  - fecha/hora con helper de `core/utils/date_format_utils.dart`;
  - metodo de pago;
  - cuenta destino (`financial_account_name` + tipo);
  - usuario o nombre registrado (`registered_by_name`) si aplica.

**Totales del bloque:**
- total abonado acumulado;
- saldo restante actual.

**Estados UX del historial:**
- vacio (`Aun no hay abonos`);
- error parcial de carga con opcion de reintentar solo el bloque.

### D. Modal/hoja para registrar abono
Usar `Get.bottomSheet` o dialog estandarizado del proyecto con:
- `PriceInputField` para monto COP;
- selector de metodo/cuenta reutilizando `PaymentMethodAccountSelector` o variante compatible;
- campo opcional de observacion;
- boton confirmar con loading.

**Validaciones en UI antes de enviar:**
- monto > 0;
- monto <= saldo pendiente;
- metodo y cuenta obligatorios;
- feedback con `CustomSnackbar` y mensajes de `FailureMapper`.

---

## 3. Modelo de datos Firestore (propuesta)

Nota: en este modulo, **todo documento** debe persistir su propio `id` dentro del payload, ademas del ID del path en Firestore.

### 3.1 Coleccion `debtors`
Documento:
- `id`
- `user_id`
- `name`
- `phone`
- `created_at`
- `updated_at`

### 3.2 Coleccion `debts`
Documento:
- `id`
- `user_id`
- `debtor_id`
- `debtor_name` (snapshot)
- `status` (`open` | `paid` | `cancelled` si se habilita futuro)
- `total_amount_cop`
- `paid_amount_cop`
- `remaining_amount_cop`
- `created_at`
- `closed_at` (nullable)
- `sale_id` (nullable; se llena al cerrar)

Subcolecciones:
- `lines/`:
  - `id`
  - `product_id`, `product_name_snapshot`
  - `unit_type`, `temperature`
  - `quantity`
  - `units_discounted`
  - `unit_price_cop`
  - `line_total_cop`
  - `sort_order`
- `payments/`:
  - `id`
  - `amount_cop`
  - `payment_method` (legacy principal)
  - `financial_account_id`
  - `financial_account_name`
  - `financial_account_type`
  - `created_at`
  - `registered_by_name` (opcional pero recomendado)

---

## 4. Reglas transaccionales criticas

## 4.1 Crear deuda (transaccion unica)
En una sola `runTransaction`:
1. Validar deudor y lineas.
2. Leer productos requeridos.
3. Validar stock suficiente por linea.
4. Descontar `stockUnits` de cada producto.
5. Crear documento `debts`.
6. Crear subcoleccion `lines`.

Resultado: deuda creada + stock actualizado o rollback completo si falla.

## 4.2 Registrar abono (transaccion unica)
En una sola `runTransaction`:
1. Leer deuda y validar `status == open`.
2. Validar monto (`> 0` y `<= remaining_amount_cop`).
3. Leer cuenta financiera destino (activa y del mismo usuario).
4. Crear documento en `payments`.
5. Actualizar deuda (`paid_amount_cop`, `remaining_amount_cop`).
6. Incrementar `financial_accounts.current_balance`.

## 4.3 Cerrar deuda y generar venta
Si despues del abono `remaining_amount_cop == 0`:
1. Marcar deuda como `paid` y `closed_at`.
2. Crear documento en `sales` con:
   - total de la deuda;
   - lineas de productos fiados (como detalle de venta);
   - trazabilidad de pagos (`payment_splits`) a partir de abonos.
3. Guardar `sale_id` en la deuda.

Nota: para compatibilidad con reglas actuales, mantener campos legacy del primer metodo de pago en el doc padre de `sales` y usar subcoleccion `payment_splits` para el detalle completo.

---

## 5. Fases de implementacion

## Fase 1 — Fundacion de datos y dominio
1. Crear modelos y params en `lib/data/models/`.
2. Definir constantes de colecciones en `firebase_service.dart`.
3. Crear `DebtFirestoreService` con metodos stub documentados (`///`).
4. Crear `DebtRepository`.
5. Exportar en barrels (`data.dart`, `repositories.dart`, `models.dart`) segun convencion actual.

**Salida esperada:** capa datos compilando sin UI completa.

## Fase 2 — Crear deuda con descuento de inventario
1. Implementar pantalla/flujo de crear deuda:
   - crear deudor desde el flujo (si no existe) y luego seleccionarlo;
   - agregar productos (lineas fiadas);
   - definir precio pactado por linea.
2. Implementar transaccion de creacion de deuda + descuento stock.
3. Integrar validaciones de stock y totales.
4. Snackbar de exito/error con `FailureMapper`.

**Salida esperada:** deuda abierta creada correctamente y stock descontado.

## Fase 3 — Abonos y cuentas financieras
1. Implementar formulario de abono con metodo y cuenta destino.
2. Implementar transaccion de abono + incremento cuenta financiera.
3. Reflejar historial de abonos y saldo pendiente en detalle de deuda.

**Salida esperada:** abonos parciales operativos y caja/banco sincronizados.

## Fase 4 — Cierre automatico y venta final
1. Implementar regla de cierre automatico cuando saldo llegue a 0.
2. Crear venta final (`sales` + `details` + `payment_splits`).
3. Guardar referencia cruzada `sale_id` en deuda.
4. Mostrar estado `Pagada` e informacion de venta en el detalle.

**Salida esperada:** flujo extremo a extremo completo de fiado a venta cerrada.

## Fase 5 — Hardening y UX final
1. Filtros por estado (`open`, `paid`) y busqueda por deudor.
2. Ajustes visuales de tarjetas/listas.
3. Control de errores de concurrencia/transaccion.
4. Optimizaciones menores y limpieza de codigo.

---

## 6. Validaciones de negocio minimas

- No permitir crear deuda sin lineas.
- No permitir lineas con cantidad <= 0 o precio <= 0.
- No permitir crear deuda si no hay stock suficiente.
- No permitir abono con monto <= 0.
- No permitir abono mayor al saldo pendiente.
- No permitir abono en deuda cerrada.
- No permitir cuenta financiera inactiva o de otro usuario.
- No permitir cierre manual si `remaining_amount_cop > 0`.

---

## 7. Pruebas recomendadas

## 7.1 Unit tests
- Modelos: `fromMap`/`fromFirestore`, calculos de totales y saldo.
- Reglas de validacion de lineas y abonos.

## 7.2 Firestore transaccional (obligatorio)
Con `fake_cloud_firestore`:
- crear deuda descuenta stock correctamente;
- rollback si stock insuficiente;
- abono incrementa cuenta y reduce saldo;
- abono final cierra deuda y crea venta.

## 7.3 Widget/smoke tests
- Pantalla crear deuda (flujo minimo).
- Pantalla detalle deuda con lista de abonos.
- Formulario de abono (validaciones basicas).

---

## 8. Integracion de rutas y bindings

- Registrar rutas nuevas en `lib/core/routes/app_pages.dart`:
  - `Routes.DEBTS`
  - `Routes.DEBT_CREATE`
  - `Routes.DEBT_DETAIL`
- Registrar bindings en `lib/core/bindings.dart`:
  - `DebtsBinding`
  - `DebtCreateBinding`
  - `DebtDetailBinding`

---

## 9. Definicion de terminado (DoD)

- Flujo completo en verde: crear deuda -> abonos -> cierre -> venta creada.
- Sin Firebase en controllers.
- Metodos publicos en servicios/repos/controladores/modelos documentados con `///`.
- Montos visibles en UI usando `.toCOP`.
- Reutilizacion de widgets de `core` validada (inputs, botones, dropdowns, snackbar).
- `flutter test` en verde.
- Actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) al cerrar el MVP.
- Si aplica: documentar reglas/indices Firestore nuevos en `docs/`.

---

## 10. Riesgos y decisiones abiertas

- **Reversion de deuda:** si en futuro se pide anular deuda abierta, definir si regresa stock total o parcial.
- **Edicion de lineas fiadas:** por ahora recomendado no editar lineas tras creacion para mantener trazabilidad; usar nuevo movimiento (abono o nueva deuda).
- **Pago unico vs pagos multiples:** `payment_splits` permite trazabilidad de abonos sin perder compatibilidad con ventas actuales.
- **Concurrencia:** dos operadores abonando al mismo tiempo deben depender de validacion transaccional del saldo restante.

Este roadmap es la guia de implementacion del modulo; cualquier ajuste funcional debe primero actualizar [`docs/REQUERIMIENTOS_DEUDAD.md`](REQUERIMIENTOS_DEUDAD.md).
