# 📘 CONTEXTO DEL PROYECTO — inventario productos

**Documento único** de contexto funcional, técnico, estado y backlog. Actualizar solo este archivo cuando cambie el producto o el código.  
**Última revisión:** 8 de abril de 2026.

---

## 🎯 Objetivo evolutivo

Evolucionar la app de inventario y ventas hacia operación diaria robusta, control financiero, trazabilidad de stock e inteligencia de márgenes. Prioridad inmediata: costos en producto, saldos de cuenta alineados con venta/compra, deudas/fiados.

---

## 🎯 Esencia del producto

Aplicación de gestión para un negocio de bebidas:

- Registro y edición de productos; inventario en **unidades reales** (`stockUnits`).
- Ventas por presentación (unidad / sixpack / caja) y temperatura; **descuento por venta** en COP.
- Historial por fecha con detalle; compras/surtido con costo y entrada de stock.
- **Alerta de reabastecimiento:** `ProductModel.needsRestock` — si `minimumThreshold > 0` usa `isStockLow()` respecto a ese umbral; si el umbral es 0, mantiene criterio legacy `stockUnits < 12`. En UI: borde rojo en la tarjeta + etiqueta **REABASTECER** arriba a la derecha; el grid muestra desglose **caja (24 u.) / sixpack (6 u.) / unidad** además del total en unidades.
- **Cuentas financieras** (`financial_accounts`): catálogo en pantalla de inventario — alta, listado en vivo, **total en cuentas activas**, baja con **transferencia transaccional** del saldo a otra cuenta (`deactivateAccount` → origen en 0, `is_active: false`).
- Ventas y compras guardan **método de pago, etiquetas legibles y cuenta** en Firestore y actualizan `current_balance` en la **misma transacción** que el movimiento de stock (venta: incremento en cuenta; compra: decremento con **validación de saldo suficiente**).
- UI pensada para **web**: `LayoutService.maxContentWidth`, `Wrap` vs carrusel en panel de cuentas; `CustomDropdownHideUnderline` en pagos y diálogos. Tarjetas de inventario usan **`StackFit.expand`** para que todas las celdas del grid tengan el mismo ancho visual.

---

## 🔄 Flujo funcional principal

- Inventario con grid/listado; **cuerpo centrado** al ancho máximo en `inventoty_page`; panel superior **Cuentas** (saldos, total, nueva cuenta, eliminar con transferencia si aplica); cada producto en grid con total unidades + líneas por presentación y estado de reabastecer si aplica.
- Venta: carrito → resumen con método/cuenta y descuento → persistencia (`SaveSaleParams`) y descuento de stock + acreditación de cuenta en **una transacción**.
- Compra: ítems con costo → método/cuenta → registro (`RegisterPurchaseParams`), suma de stock y débito de cuenta en **una transacción** (rechazo si saldo insuficiente).
- Historial de ventas: listado, detalle, filtro por fechas; `SaleModel` incluye subtotal previo a descuento, monto de descuento, total final, método, etiqueta de método, id y nombre de cuenta.
- **Lectura de compras:** `PurchaseFirestoreService.getPurchases({DateTime? onDate})` — todas las compras ordenadas por `date` descendente, o filtro por **día calendario local** (puede requerir **índice compuesto** en Firestore para `where` + `orderBy` en `date`).

---

## 🏗️ Stack y arquitectura

| Capa | Rol |
|------|-----|
| **Controllers** | UI y estado (GetX); **sin** `FirebaseFirestore` directo. |
| **Repositories** | Orquestación de casos de uso; mapeo de mapas Firestore → modelos cuando el servicio devuelve `Map`. |
| **Services** | Firestore/Firebase; `collection` / `doc` / transacciones. |
| **Models** | DTOs y `fromFirestore` / `fromMap` donde aplique; params de operación (`SaveSaleParams`, `RegisterPurchaseParams`). |

- **Frontend:** Flutter 3.x · **Estado/rutas:** GetX · **Backend:** Firebase Auth + Firestore.
- **Inyección:** `lib/core/bindings.dart` (`MainBindings`, `InventoryBinding`, etc.).
- **Errores:** `AppFailure` + `FailureMapper` + snackbars; servicios lanzan fallos mapeados.
- **Transacciones:** `FirebaseService.runTransaction` — baja de cuenta con transferencia; **ventas y compras** (stock + saldo de cuenta + documento en una sola transacción).

**Flujo de dependencias:** `Controller → Repository → Service → Firestore`

**Convenciones de nombre:** `*FirestoreService`, `*Repository`, `*Controller`, `*Model`, `collectionName*` en `firebase_service.dart`, rutas en `Routes.*`, moneda con extensión **`.toCOP`**.

**Capa financiera en servicio:** `FinancialFirestoreService.watchActiveAccounts()` devuelve `Stream<List<Map<String, dynamic>>>` (mapas con `'id'` de documento), **no** modelos de dominio; `FinancialRepository` construye `FinancialAccountModel` para la UI.

---

## 📦 Reglas de datos (inventario y ventas)

- Stock en unidades base; multiplicadores: unidad **1**, sixpack **6**, caja **24**.
- En UI de inventario: `stockBoxes = stockUnits ~/ 24`, `stockSixpacks = (stockUnits % 24) ~/ 6`, `stockLooseUnits = stockUnits % 6`.
- Precios dinámicos por claves (ej. `unit_fria`, `sixpack_clima`).
- Venta con `discount_amount`, `subtotal_before_discount`, `total_final` (y campos de pago/cuenta) para auditoría e historial.
- Operaciones críticas de stock atómicas vía transacciones en venta/compra.

**Colección `financial_accounts` (snake_case en Firestore):** `name`, `account_type` (`cash`|`bank`), `current_balance` (int COP), `is_active`, `created_at`, `updated_at`. Los documentos `sales` y `purchases` actúan como registro contable con `payment_method`, `payment_method_label`, `financial_account_id`, `financial_account_name` (u homólogos en ventas según persistencia actual).

**Compras:** documento raíz con `total_cost`, detalle en subcolección reutilizando la misma convención que detalle de ventas (`collectionNameSalesDetail`); cada línea incluye `units_added` (incremento de stock).

---

## 🗂️ Estructura de carpetas (referencia)

```text
lib/
├── core/
│   ├── bindings.dart
│   ├── errors/                 # AppFailure, FailureMapper
│   ├── extensions/             # CurrencyExtension (.toCOP)
│   ├── middleware/
│   ├── routes/
│   ├── services/               # Logger, StockMovement, LayoutService
│   └── widgets/                # custom_dropdown_hide_underline, snackbars, inputs
├── data/
│   ├── models/                 # product, sales, cart, financial_account, save_sale_params, register_purchase_params, …
│   ├── repositories/           # auth, producto, sales, purchase, financial, …
│   └── services/               # *_firestore_service, firebase_service
├── modules/
│   ├── auth/
│   ├── home/                   # financial_accounts_controller, financial_accounts_section
│   ├── inventory/              # inventoty_page (panel cuentas + grid, CardInventoryProduct)
│   ├── sales/
│   ├── purchase/
│   ├── debts/                  # base / evolución
│   └── transactions/
├── firebase_options.dart
└── main.dart
```

---

## ✅ Implementado (consolidado)

### Autenticación y núcleo

- Autenticación, middleware de rutas, sesión.
- **Core:** `StockMovementService`, `LoggerService`, `LayoutService` (breakpoints web), manejo de errores centralizado (`AppFailure` / `FailureMapper`).

### Inventario y producto

- Listado en tiempo real, búsqueda/filtro por nombre, formulario de producto (precios por matriz, umbral mínimo).
- **`ProductModel`:** `fromFirestore`, precios por presentación/temperatura, `calculateStockDiscount`, getters `stockBoxes` / `stockSixpacks` / `stockLooseUnits`, `hasLowStock`, `needsRestock`, `isStockLow()` cuando aplica umbral.
- **Página inventario (`inventoty_page`):** `GridView` con `LayoutService.crossAxisCountForWidth`; tarjeta con `Stack` + `StackFit.expand`, borde rojo + badge **REABASTECER** si `needsRestock`; texto de stock por tipo de presentación.
- **`InventoryController`:** `lowStockProducts` filtrado por `needsRestock`.

### Ventas e historial

- Carrito, presentación/temperatura, descuento global, método y cuenta, persistencia transaccional (stock + cuenta + documento + detalles).
- **`SaveSaleParams`:** DTO único para `SalesFirestoreService.saveSale` (ítems, montos, usuario, `paymentMethod`, `paymentMethodLabel`, `financialAccountId`, `financialAccountName`).
- Historial: controlador/página de historial; **`SaleModel`** con descuentos, totales y campos de cuenta/método para UI y lectura desde Firestore.

### Compras

- Surtido con costo por línea, validación de ítems, método y cuenta desde listado de cuentas activas (no texto libre).
- **`RegisterPurchaseParams`:** carrito, usuario, `paymentMethod`, `paymentMethodLabel`, `financialAccountId`, `financialAccountLabel` (persistido como nombre de cuenta en documento).
- **`PurchaseFirestoreService.registerPurchase`:** transacción con lectura de saldo, incremento de `stockUnits` por producto, decremento de `current_balance`, escritura de compra y detalles.
- **`getPurchases({DateTime? onDate})`:** listado completo o por día; **`PurchaseRepository`** expone el caso de uso (mapas + id). *Pendiente de producto:* pantalla de historial de compras si se desea.

### Finanzas

- **`FinancialFirestoreService`:** `watchActiveAccounts` (mapas), `createAccount`, `deactivateAccount` con transferencia transaccional.
- **`FinancialRepository`**, **`FinancialAccountsController`** (`totalBalanceAcrossAccounts`), UI **`financial_accounts_section`** (total, alta, baja con transferencia).

### Documentación en código

- Comentarios `///` ampliados en servicios/repositorios/modelos tocados (ventas, compras, finanzas, params de guardado), describiendo transacciones, stock y reglas de saldo.

---

## ❌ Pendiente o incompleto (gaps principales)

- **Costos/margen** en `ProductModel` y formulario de producto (costo caja, sugerencia de precio, etc.).
- **UI historial de compras** (los datos ya se pueden obtener vía repositorio/servicio); índice Firestore si la query por día falla en consola.
- **Conciliación / dashboard financiero ampliado** (totales del día desde `sales`/`purchases`).
- **Deudas/fiados** (módulo completo).
- **Anulación de ventas** con reversión de stock (y reverso de saldo en cuenta cuando aplique).
- **Reportes de utilidad neta**; descuento en métricas de ingresos.
- **Roles** (dueño/ayudante), exportaciones PDF/CSV, tests automatizados.
- Refinar validaciones estrictas cash/bank en selectores de cuenta.

---

## 🗺️ Roadmap por horizonte

### Fase 1 — Operación y finanzas base (corto plazo)

- Auth y errores: **hecho** base.
- Costos y precios en producto: **pendiente**.
- Caja/cuentas: catálogo + UI + transferencia en baja **hecho**; movimiento de saldo con venta/compra **hecho**.
- Descuento por venta: **hecho**; en reportes: **pendiente**.
- Inventario: desglose caja/sixpack/unidad y alerta visual de reabastecer **hecho**.

### Fase 2 — Expansiones (mediano plazo)

- Anulación de ventas (stock + auditoría; saldo cuando aplique).
- Reportes de utilidad neta.

### Fase 3 — Escala (largo plazo)

- Dashboard ejecutivo, exportaciones, roles.

---

## 🛠️ Plan técnico destacado (por archivo)

| Área | Archivos / notas |
|------|------------------|
| Producto / stock UI | `product_model.dart` — umbrales, desglose 24/6/unidad, `needsRestock`. |
| Grid inventario | `inventoty_page.dart` — `CardInventoryProduct`, `StackFit.expand`, `LayoutBuilder` + `crossAxisCount`. |
| Venta + saldo | `sales_firestore_service.dart` — `saveSale(SaveSaleParams)`, transacción stock + cuenta + docs. |
| Compra + saldo | `purchase_firestore_service.dart` — `registerPurchase`, `getPurchases`; validación de saldo. |
| DTOs persistencia | `save_sale_params.dart`, `register_purchase_params.dart`. |
| Historial ventas | `sales_models.dart` (`SaleModel`), `history_sales_*`, `SalesRepository` / servicio según implementación. |
| Finanzas | `financial_firestore_service.dart` (streams de mapas), `financial_repository.dart`, `financial_accounts_*`. |
| Auth rutas | `auth_middleware.dart`, `auth_repository.dart`. |

**DoD módulo financiero (objetivo):** venta/compra no confirman sin actualización coherente de saldo; historial de docs con cuenta; panel refleja saldos alineados con operaciones reales. **Estado:** cumplido en escritura transaccional; pendiente reporting agregado.

---

## 📋 Backlog accionable (tareas abiertas)

Marcar en este mismo documento al completar (`[x]` / `[ ]`).

### Prioridad alta

- [ ] Campos y UI de costo/margen en producto (`costPerBox`, `costPerUnit`, `targetMargin`, formulario).
- [x] Integrar `current_balance` en la escritura de venta (transacción unificada).
- [x] Integrar `current_balance` en la escritura de compra (transacción unificada).
- [ ] Módulo deudas/fiados (modelos, servicio, repositorio, UI, opción en venta).
- [ ] Estandarizar try/catch + `FailureMapper` en todos los servicios que falten; mensajes UI uniformes.

### Prioridad media

- [ ] Anulación de ventas (`cancelSale`, stock, auditoría + saldo).
- [ ] Reportes utilidad neta y uso de descuento en métricas.
- [ ] Validación estricta cuenta tipo caja vs banco según método de pago.
- [ ] Agregados del día / conciliación desde `sales` y `purchases`.
- [ ] Pantalla historial de compras consumiendo `getPurchases`; crear índice Firestore si aplica.

### Prioridad baja

- [ ] Dashboard ejecutivo, export PDF/CSV, roles dueño/ayudante.
- [ ] Tests stock/moneda; revisión de índices Firestore para históricos.
- [ ] `toFirestore` en `FinancialAccountModel` si se edita cuenta desde cliente sin servicio dedicado.
- [ ] Ledger `financial_movements` solo si aparecen ajustes sin venta/compra.

### Ya cubierto (no reabrir como tarea nueva)

Auth base, `AppFailure`/`FailureMapper`, Logger, StockMovement, descuento venta, catálogo cuentas con total y baja+transferencia, trazabilidad pago en venta/compra (códigos + etiquetas), `CustomDropdownHideUnderline`, `LayoutService` + centrado inventario, **`SaveSaleParams` / `RegisterPurchaseParams`**, **`getPurchases` en servicio/repositorio**, **`SaleModel`** con campos de descuento y cuenta, **inventario: desglose por presentación + badge reabastecer + tarjetas de ancho uniforme en grid**, **`FinancialFirestoreService.watchActiveAccounts` → mapas**, documentación `///` en capas tocadas.

---

## 🧭 Criterios técnicos vigentes

- Comentarios `///` en métodos públicos de services, repositories, models y controllers (especialmente stock y transacciones).
- Moneda con **`.toCOP`**; modelos con `fromFirestore` / `fromMap` según capa.
- Controllers sin Firebase directo; lógica Firestore en services.
- Servicios de lectura masiva pueden devolver `Map<String, dynamic>` con `id`; repositorio mapea a modelos.

---

## 🎯 Objetivo operativo

App estable, trazable y auditable para el día a día: inventario consistente (unidades y vista por caja/sixpack/unidad), ventas y compras seguras con saldos alineados, visibilidad financiera en panel de cuentas y datos listos para reportes futuros.
