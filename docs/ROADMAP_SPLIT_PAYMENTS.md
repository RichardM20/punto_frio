# Roadmap: pago mixto (efectivo + transferencia) en ventas y compras

**Objetivo:** permitir que una venta o compra reparta el monto entre **como máximo dos cuentas**: en pago mixto, **una de efectivo** y **una bancaria** (no más splits, no más combinaciones), manteniendo **una sola transacción** Firestore por operación (stock + documento + movimientos de saldo).

**Orden de implementación:** de abajo hacia arriba en la pila (modelo/DTO → servicio → repositorio → controller → UI), para que cada fase compile y pueda probarse antes de la siguiente.

**Referencia de arquitectura:** [`ARCHITECTURE.md`](ARCHITECTURE.md) (Controller → Repository → Service). Actualizar [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) cuando el alcance quede cerrado en producción.

---

## Fase 0 — Contrato de datos (Firestore + DTO)

| # | Tarea | Detalle |
|---|--------|---------|
| 0.1 | Definir forma en Firestore | Array en el documento raíz de venta/compra, p. ej. `payment_splits`: lista de mapas `{ financial_account_id, financial_account_name, amount_cop, payment_method, payment_method_label }`. Opcional: `payment_mode: "single" \| "split"` para informes. |
| 0.2 | Reglas de negocio | **`payment_splits.length`** solo puede ser **1** (un solo medio/cuenta) o **2** (mixto). Más de 2 elementos → `ValidationFailure`. Con **2 splits**: obligatorio **un tramo efectivo** (`cash` / cuenta tipo efectivo) y **un tramo bancario** (`bank` / cuenta tipo banco), `financial_account_id` distintos. Con **1 split**: el comportamiento actual (una sola cuenta). `amount_cop` entero **> 0** en cada split; `sum(amount_cop) == total` (venta) o `== total_cost` (compra). |
| 0.3 | Compatibilidad hacia atrás | Documentos viejos sin `payment_splits`: en lectura, construir una lista de un solo elemento desde `financial_account_*`, `payment_method*`, `total`/`total_cost`. En escritura nueva, rellenar también el primer split o dejar campos legacy sincronizados con el primer split (decisión única en el equipo). |
| 0.4 | DTO en Dart | Nuevo tipo inmutable, p. ej. `PaymentSplit` en `lib/data/models/`, con `toMap()` / `fromMap` para Firestore y documentación `///` (montos en COP, vínculo a cuenta). |
| 0.5 | Params | Extender `SaveSaleParams` y `RegisterPurchaseParams` con `List<PaymentSplit> paymentSplits` con longitud 1 o 2 únicamente (o reemplazar pares cuenta/método únicos si se unifica el API). El servicio valida tope y composición efectivo+banco cuando hay 2 ítems. |

**Criterio de hecho:** tests manuales o unitarios de `fromFirestore` / mapeo de splits; documentos legacy siguen mostrándose.

---

## Fase 1 — Servicios Firestore (transacción)

| # | Tarea | Detalle |
|---|--------|---------|
| 1.1 | `SalesFirestoreService.saveSale` | Validar unicidad de `financial_account_id` en la lista. Por cada split: `get` de cuenta, `is_active`, `transaction.update(ref, { current_balance: increment(amount) })` (un `update` por split; al no haber duplicados, cada ref es distinta). Persistir `payment_splits` en el `set` del documento de venta. Mantener o derivar campos legacy si aplica. |
| 1.2 | `PurchaseFirestoreService.registerPurchase` | Para cada split: leer saldo y validar `balance >= amount` **por cuenta** antes de debitar. Luego `increment(-amount)` por cuenta. Persistir `payment_splits` en el doc de compra. |
| 1.3 | Documentación `///` | Describir reparto, atomicidad y errores (`ValidationFailure`: más de 2 splits, mezcla inválida sin efectivo+banco cuando hay 2, suma distinta, cuenta repetida, cuenta inactiva, saldo insuficiente en compras). |
| 1.4 | Tope fijo de cuentas en transacción | **Solo se admiten hasta 2 splits** (1 cuenta en pago simple, 2 en mixto). No hay flujo ni API para añadir un tercer tramo. En transacción: como máximo **2 lecturas/updates** de documentos en `financial_accounts` por venta/compra (más productos/stock), acotado y alineado con el límite práctico de Firestore. Lecturas de datos legacy con `payment_splits.length > 2`: tratar como error o mostrar advertencia según política de migración. |

**Criterio de hecho:** venta/compra de prueba con dos cuentas; saldos correctos; rollback si una cuenta falla (toda la transacción falla).

---

## Fase 2 — Repositorios

| # | Tarea | Detalle |
|---|--------|---------|
| 2.1 | `SalesRepository.saveSale` | Aceptar `List<PaymentSplit>` (o construir lista de un elemento desde la firma actual durante la migración). Pasar a `SaveSaleParams`. |
| 2.2 | `PurchaseRepository.savePurchase` | Igual con `RegisterPurchaseParams`. |
| 2.3 | Firmas | Preferir una firma clara: o solo `paymentSplits`, o parámetros nombrados opcionales con deprecación de cuenta única; evitar duplicar totales incoherentes entre lista y `total`. |

**Criterio de hecho:** controllers pueden llamar al repo con dos splits sin tocar Firebase directamente.

---

## Fase 3 — Modelos de lectura (`fromFirestore`)

| # | Tarea | Detalle |
|---|--------|---------|
| 3.1 | `SaleModel` | Añadir `List<PaymentSplit> paymentSplits` (o modelo de vista equivalente). `fromFirestore`: si hay array, parsear; si no, lista de un elemento desde campos actuales. |
| 3.2 | `PurchaseModel` | Mismo patrón. |
| 3.3 | Listados de historial | En tarjetas como `history_sale_card.dart` y `purchase_card.dart` (u homólogas): reflejar cómo se pagó — con **1** split, igual que hoy (método · cuenta); con **2**, resumen legible (“Mixto” + montos o dos líneas breves con `.toCOP`) para distinguir venta/compra simple de mixta. |
| 3.4 | **Detalle de venta y compra (obligatorio)** | El desglose de pago debe **verse en el detalle** para saber exactamente cómo se cobró o pagó. Los `payment_splits` están en el **documento padre** de la venta/compra, **no** en la subcolección de líneas (`getSaleDetails` / detalle de ítems solo traen productos). Ampliar **`DetailSaleModal`** (`detail_sale_modal.dart`): sección “Pago” con cada split — método (`payment_method_label`), cuenta (`financial_account_name`), monto (`amount_cop` con `.toCOP`). Ampliar **`PurchaseDetailSheet`** (`purchase_detail_sheet.dart`): mismo criterio usando `PurchaseModel.paymentSplits`. El controller de historial (`HistoryController`, `PurchaseHistoryController`) debe tener disponible la cabecera (`SaleModel` / `PurchaseModel`) con splits al abrir el modal/hoja (pasar el modelo al widget o guardarlo al seleccionar la fila), sin depender solo de las líneas de detalle. |
| 3.5 | Datos legacy | Documentos sin array: un solo bloque de pago derivado de campos actuales. Si un doc tuviera más de 2 splits en array, política de mensaje o vista degradada. |

**Criterio de hecho:** listados, **modales/hojas de detalle** y modelos reflejan el pago (1 o 2 tramos con montos); el usuario puede auditar venta/compra desde el historial.

---

## Fase 4 — Controllers (GetX)

| # | Tarea | Detalle |
|---|--------|---------|
| 4.1 | `SalesController` | Estado: entre **1 y 2** métodos de pago en lista (cada ítem: tipo/cuenta + monto). La UI no debe permitir más de 2 ítems (ver Fase 5). Con **2 ítems**, validar composición **efectivo + banco**; con **1 ítem**, una sola cuenta. Validar `sum(amounts) == total` y rechazar >2 splits aunque alguien manipule estado. |
| 4.2 | `PurchaseController` | Igual: lista de 1 o 2 métodos con montos y `totalPurchaseCost`; mismas reglas de tope y efectivo+banco cuando hay 2. |
| 4.3 | Sincronización de cuentas | Cada fila usa `accountsOfType` según el tipo de esa fila. Con **2 filas**, una debe ser efectivo y otra banco (sin dos del mismo tipo). Al **agregar** el segundo método desde la UI, fijar o restringir el tipo al complementario del primero. |
| 4.4 | `confirmSale` / `confirmPurchase` | Armar `List<PaymentSplit>` (longitud 1 o 2) y llamar al repositorio; mensajes claros (suma incorrecta, cuenta faltante, **misma cuenta en más de un tramo**, más de 2 métodos). La UI impide superar 2 métodos; el servicio es respaldo. |

**Criterio de hecho:** flujo completo desde controller con datos válidos e inválidos sin tocar UI aún (tests o logs).

---

## Fase 5 — UI

Flujo previsto (venta y compra, mismo patrón):

1. En el **resumen** (`sales_summary` / resumen de compra) se muestra la lista de métodos de pago ya añadidos (método, cuenta, monto con `.toCOP`).
2. Un botón con el texto **«Agregar método de pago»** abre un **modal** (o bottom sheet coherente con el resto de la app).
3. En el modal: elegir **método de pago** ([`AccountType`](../lib/data/models/account_type.dart)), **cuenta** (filtrada por ese tipo), **monto** en COP; acción confirmar agrega el tramo y **cierra el modal**; el nuevo ítem aparece de inmediato en el resumen.
4. El botón **«Agregar método de pago»** solo se muestra si hay **menos de 2** tramos; con **2** tramos en el resumen, el botón **no debe mostrarse** (oculto). Opcional: quitar un tramo desde el resumen hace reaparecer el botón si queda 1 ítem.

| # | Tarea | Detalle |
|---|--------|---------|
| 5.1 | Modal de alta | Widget reutilizable (valorar `core/` o por módulo): campos método + cuenta + monto; validar monto > 0 y reglas de negocio antes de cerrar y devolver un `PaymentSplit` (o DTO de UI) al controller. |
| 5.2 | Botón «Agregar método de pago» | Etiqueta literal **«Agregar método de pago»**; al pulsar, abre el modal de 5.1. **Oculto** cuando la lista en resumen ya tiene **2** elementos. |
| 5.3 | Resumen venta | En `sales_summary.dart` (y barra inferior si aplica): lista de tramos añadidos + botón 5.2; integrar con `SalesController`. |
| 5.4 | Resumen compra | En `detail_sumary_cart.dart` (o equivalente): mismo comportamiento con `PurchaseController`. |
| 5.5 | UX post-agregado | Botón “repartir 50/50” opcional cuando hay **dos** tramos; al cambiar total del carrito/descuento, avisar si la suma deja de coincidir; confirmar deshabilitado hasta que cuadre. Con 2 tramos: **efectivo + banco** (en el segundo alta por modal, restringir tipo al complementario del ya añadido). |
| 5.6 | `PaymentMethodAccountSelector` | Reutilizar **dentro del modal** (o equivalente) para método + cuenta; el monto es campo adicional en el mismo modal. |
| 5.7 | Historial y detalle | Tras Fase 3.4: en **detalle de venta** y **detalle de compra** la sección de pago debe listar cada método con su monto; coherente con lo guardado en Firestore. Revisar que al abrir detalle no se pierda la cabecera (solo líneas de producto no bastan). |

**Criterio de hecho:** desde el resumen de venta/compra, **«Agregar método de pago»** abre modal (método, cuenta, monto); al confirmar, el tramo aparece en el resumen; con 2 tramos el botón **no** se muestra; **historial/detalle** muestran el desglose de pago.

---

## Fase 6 — Cierre

| # | Tarea | Detalle |
|---|--------|---------|
| 6.1 | `PROJECT_CONTEXT.md` | Describir pago mixto, campos Firestore y prioridad de reportes. |
| 6.2 | Reglas Firestore / índices | Si solo escribes en transacción existente, suele no requerir índice nuevo; revisar si alguna query filtra por `payment_splits`. |
| 6.3 | QA manual | **«Agregar método de pago»** abre modal, completa método/cuenta/monto y ver ítem en resumen; repetir hasta 2; con 2 tramos el botón **no** visible; **detalle** de venta/compra y listado historial coherentes; payload 3 splits rechazado en servicio; cuenta duplicada; saldo insuficiente (compra); stock insuficiente (venta); legacy. |

---

## Resumen del orden de trabajo (checklist rápido)

1. `PaymentSplit` + extensión de `SaveSaleParams` / `RegisterPurchaseParams` + decisión legacy en Firestore.  
2. `SalesFirestoreService` + `PurchaseFirestoreService` (validación: 1–2 splits, mixto = cash+bank + múltiples `increment` acotados).  
3. `SalesRepository` + `PurchaseRepository`.  
4. `SaleModel` + `PurchaseModel` + listados/historial + **detalle** (`DetailSaleModal`, `PurchaseDetailSheet`) con `payment_splits`.  
5. `SalesController` + `PurchaseController`.  
6. Widgets y pantallas de venta/compra (captura).  
7. Documentación de producto y QA (incluye verificación en detalle).  

---

## Riesgos y decisiones explícitas

- **Totales:** el total del documento (`total` / `total_cost`) sigue siendo la fuente de verdad; los splits deben coincidir exactamente.  
- **Tope de splits:** como máximo **2**; con 2 siempre **efectivo + banco** ([`AccountType`](../lib/data/models/account_type.dart) `cash` y `bank`). En resumen de venta/compra: botón **«Agregar método de pago»** → **modal** (método, cuenta, monto) → ítem visible en el resumen; el botón **desaparece** con 2 tramos. El servicio valida el tope por si el estado se alterara.  
- **Unicidad de cuenta:** no puede repetirse `financial_account_id` dentro de `payment_splits`; validar en servicio y UI.  
- **Compras:** la validación de saldo es **por cuenta** según el monto asignado a cada una (como máximo dos cuentas).  
- **Informes:** si hoy agrupan por `payment_method` a nivel documento, definir si ventas mixtas usan etiqueta compuesta, `mixed`, o solo el array `payment_splits`.  
- **Trazabilidad en UI:** el detalle de venta/compra debe dejar claro **cómo** se pagó (montos por cuenta/método); esa información sale del doc padre, no del detalle de líneas de producto.
