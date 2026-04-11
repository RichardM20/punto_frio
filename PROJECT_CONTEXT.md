# 📘 CONTEXTO DEL PROYECTO — inventario productos

**Documento principal** de contexto funcional, estado implementado/pendiente y backlog. Actualizarlo cuando cambie el producto o las prioridades. Las **normas de arquitectura, carpetas, capas y tamaño de archivos** están en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).  
**Última revisión:** 11 de abril de 2026.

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
- UI pensada para **web**: `LayoutService.maxContentWidth`, métricas `financialAccountsLayoutForWidth` / `FinancialAccountsLayoutMetrics` para el panel de cuentas (`Wrap` vs carrusel, padding); `CustomDropdownHideUnderline` en pagos y diálogos. Tarjetas de inventario usan **`StackFit.expand`** para que todas las celdas del grid tengan el mismo ancho visual.
- **Shell principal (`HomePage`):** cuatro destinos — Inventario, Ventas, Compras, Deudas (placeholder). Con ancho **> 600 px** se usa **`HomeNavigationRail`** + contenido; con **≤ 600 px** solo el cuerpo y **`HomeBottomNavigationBar`**. Destinos centralizados en **`home_nav_destinations.dart`**.
- **Módulo `financial/`** (separado de `home/`): controlador de cuentas, sección en inventario, diálogos de alta/baja y **`AccountChip`**. En **core**, **`PaymentMethodAccountSelector`** unifica método de pago (`AccountType`) + cuenta filtrada por tipo, alineado con `FinancialAccountsController.accountsOfType`, para resúmenes de venta y compra.

---

## 🔄 Flujo funcional principal

- Inventario con grid/listado; **cuerpo centrado** al ancho máximo en `inventoty_page`; panel superior **Cuentas** (saldos, total, nueva cuenta, eliminar con transferencia si aplica); cada producto en grid con total unidades + líneas por presentación y estado de reabastecer si aplica.
- Venta: carrito → resumen con método/cuenta y descuento → persistencia (`SaveSaleParams`) y descuento de stock + acreditación de cuenta en **una transacción**.
- Compra: ítems con costo → método/cuenta → registro (`RegisterPurchaseParams`), suma de stock y débito de cuenta en **una transacción** (rechazo si saldo insuficiente).
- Historial de ventas: pantalla **`HistoryPage`** con resumen del día, **filtro por día** (`pickCalendarDayForFilter` + `HistoryController.filterDay` / `loadSalesForDay`), pull-to-refresh, detalle en **bottom sheet** (`DetailSaleModal`). Datos vía `SalesRepository.getSales({DateTime? onDate})` (día concreto o, si se usara `onDate: null`, todas — la UI usa un día). `SaleModel` incluye subtotal previo a descuento, descuento, total final, método, cuenta.
- Historial de compras: pantalla **`PurchaseHistoryPage`** (acceso desde ícono historial en registrar compra), mismo patrón de **filtro por día**, refresh y detalle en **`PurchaseDetailSheet`**. Modelos **`PurchaseModel`** / **`PurchaseDetailModel`** (`fromFirestore`); repositorio expone `getPurchases` y `getPurchaseDetails` tipados; servicio **`getPurchaseDetails`** lee subcolección de detalle bajo cada compra.
- **Lectura masiva compras/ventas por día:** queries con `where` + `orderBy` en `date` pueden requerir **índice compuesto** en consola Firebase.

---

## 🏗️ Stack y arquitectura

Resumen aquí; **detalle normativo** (nuevo módulo, límites de líneas, checklist): [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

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
- **Costo referencial:** `costPerBoxCOP` (COP por caja de 24). Costo por unidad para márgenes: `costPerBoxCOP ~/ 24`; costo por presentación: ese unitario × multiplicador.
- **% margen objetivo (por temperatura de venta):** `targetMarginPercentAmbient`, `targetMarginPercentCold` (entero, **margen bruto sobre el precio**: `(P−costo)/P`). Precio sugerido: `P = costo / (1 − %/100)` y luego redondeo **hacia arriba** (`roundSuggestedPriceCOPUp`: bajo 1000 COP a múltiplo de 100; desde 1000 COP a múltiplo de 1000). En formulario: hints bajo cada precio y toque para aplicar.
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
│   ├── utils/                  # calendar_day_filter_picker (selector de día reutilizable)
│   └── widgets/                # custom_dropdown_hide_underline, snackbars, inputs, payment_method_account_selector
├── data/
│   ├── models/                 # product, sales, purchase_*, cart, financial_account, save_sale_params, register_purchase_params, …
│   ├── repositories/           # auth, producto, sales, purchase, financial, …
│   └── services/               # *_firestore_service, firebase_service
├── modules/
│   ├── auth/
│   ├── home/                   # HomePage, HomeController, NavigationRail / BottomNav, destinos
│   ├── financial/              # FinancialAccountsController, FinancialAccountsSection, diálogos cuenta, AccountChip
│   ├── inventory/              # inventoty_page (panel cuentas + grid, CardInventoryProduct, product_form_page_detail)
│   ├── sales/                  # history_sales_page, HistoryController, carrito/resumen/historial (widgets asociados)
│   ├── purchase/               # purchase_page, purchase_history_*, PurchaseHistoryController, detail sheet, widgets carrito/resumen
│   ├── debts/                  # placeholder (barrel mínimo; feature pendiente)
│   └── transactions/           # reservado (barrel mínimo; sin implementación aún)
├── firebase_options.dart
└── main.dart
```

---

## ✅ Implementado (consolidado)

### Autenticación y núcleo

- Autenticación, middleware de rutas, sesión.
- **Core:** `StockMovementService`, `LoggerService`, `LayoutService` (breakpoints web, métricas panel cuentas), **`pickCalendarDayForFilter`** (`core/utils/calendar_day_filter_picker.dart`), **`PaymentMethodAccountSelector`** (`core/widgets/payment_method_account_selector.dart`) para venta/compra, manejo de errores centralizado (`AppFailure` / `FailureMapper`).
- **`main.dart`:** `WidgetsFlutterBinding.ensureInitialized()`, `await initializeDateFormatting('es')` (requerido para `DateFormat` con locale), dependencia **`flutter_localizations`** con `localizationsDelegates` (`GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations`, `GlobalCupertinoLocalizations`), `locale` / `fallbackLocale` `es` — necesario para **`showDatePicker`** y textos Material localizados.

### Inventario y producto

- Listado en tiempo real, búsqueda/filtro por nombre, formulario de producto (matriz de precios con **sugerencias** por costo y % al clima/fría; al cambiar el **texto** del **costo por caja** o de **cualquier % de margen** se **vacían** las celdas de precio; listeners + `onChanged`, triple snapshot de strings y `setState` del padre).
- **`ProductModel`:** `fromFirestore`, precios por presentación/temperatura, **`costPerBoxCOP`**, **`targetMarginPercentAmbient`** / **`targetMarginPercentCold`**, `suggestedPriceFromCostAndMarginPercent` / `roundSuggestedPriceCOPUp` / `suggestedPriceForPresentation`, `costPerUnitFromBox`, `costCOPForPresentation` / `grossMarginCOP`, `calculateStockDiscount`, getters de stock y `needsRestock`.
- **Página inventario (`inventoty_page`):** `GridView` con `LayoutService.crossAxisCountForWidth`; tarjeta **`CardInventoryProduct`** con `Stack` + `StackFit.expand`, borde rojo + badge **REABASTECER** si `needsRestock`; texto de stock por tipo de presentación. Formulario: **`product_form_page_detail`**, **`BuildStockBreakdownTable`**, **`BuildPriceMatrix`**, **`BuildMarginMatrix`**.
- **`InventoryController`:** `lowStockProducts` filtrado por `needsRestock`.

### Ventas e historial

- Carrito, presentación/temperatura, descuento global, método y cuenta, persistencia transaccional (stock + cuenta + documento + detalles).
- **`SaveSaleParams`:** DTO único para `SalesFirestoreService.saveSale` (ítems, montos, usuario, `paymentMethod`, `paymentMethodLabel`, `financialAccountId`, `financialAccountName`).
- Historial: **`HistoryController`** (`filterDay`, `loadSalesForDay`, `refreshCurrentDay`, detalle `loadDetails`); **`HistoryPage`** con banner/resumen del día, lista (**`HistorySalesList`**, filas **`HistorySaleCard`** con hora, descuento, método/cuenta y total `.toCOP`) y **`DetailSaleModal`** en bottom sheet. **`SalesFirestoreService.getSales({DateTime? onDate})`** y **`SalesRepository.getSales`** / atajo **`getSalesToday()`** → `getSales(onDate: DateTime.now())`. **`SaleModel`** con descuentos, totales y cuenta/método.
- Carrito de venta: ítems con **`BuildCartItem`** y selectores de presentación/temperatura existentes; coherencia visual con el resto del módulo.

### Compras

- Surtido con costo por línea, validación de ítems, método y cuenta desde listado de cuentas activas (no texto libre).
- **`RegisterPurchaseParams`:** carrito, usuario, `paymentMethod`, `paymentMethodLabel`, `financialAccountId`, `financialAccountLabel` (persistido como nombre de cuenta en documento).
- **`PurchaseFirestoreService.registerPurchase`:** transacción con lectura de saldo, incremento de `stockUnits` por producto, decremento de `current_balance`, escritura de compra y detalles.
- **`PurchaseFirestoreService`:** `getPurchases`, **`getPurchaseDetails(purchaseId)`** (subcolección `details` bajo compra).
- **`PurchaseRepository`:** `getPurchases` → `List<PurchaseModel>`, `getPurchaseDetails` → `List<PurchaseDetailModel>` (mapas solo en servicio).
- **UI compras:** flujo de registro con widgets de carrito/resumen (**`AddPurchaseProduct`**, banners de resumen/revisión, **`PurchaseReviewSummaryBar`**, **`DetailSumaryCart`**, etc., según pantalla). **UI historial compras:** **`PurchaseHistoryController`** (`InventoryBinding`), **`PurchaseHistoryPage`**, tarjetas **`PurchaseCard`**, **`PurchaseDetailSheet`**; entrada desde **`PurchasePage`** (AppBar historial).

### Finanzas

- **`FinancialFirestoreService`:** `watchActiveAccounts` (mapas), `createAccount`, `deactivateAccount` con transferencia transaccional.
- **`FinancialRepository`**, **`FinancialAccountsController`** en **`lib/modules/financial/`** (`totalBalanceAcrossAccounts`), UI **`FinancialAccountsSection`** embebida en inventario, diálogos **`CreateAccountDialog`** / **`DeleteAccountDialog`** (archivo `detele_account_dialog.dart`), **`AccountChip`**. Registrado en **`InventoryBinding`** junto al resto del módulo inventario/ventas/compras.

### Home (contenedor de app)

- **`HomeController`** + **`HomePage`**: conmutación de índice entre pantallas; **`HomeNavigationRail`**, **`HomeBottomNavigationBar`**, **`HomeNavDestinations`**. Sin lógica de cuentas (movida al módulo **`financial`**).

### Documentación en código

- Comentarios `///` ampliados en servicios/repositorios/modelos tocados (ventas, compras, finanzas, params de guardado), describiendo transacciones, stock y reglas de saldo.

---

## ❌ Pendiente o incompleto (gaps principales)

- Sugerencia de precio por **margen objetivo** (UI) y uso de costo en reportes agregados.
- Índice Firestore si la query por día (`sales` / `purchases`) falla en consola.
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
- Costos y precios en producto: **costo por caja + márgenes en formulario hecho**; reporting agregado pendiente.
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
| Producto / stock UI | `product_model.dart` — `costPerBoxCOP`, umbrales, desglose 24/6/unidad, `needsRestock`, márgenes `grossMarginCOP`. |
| Grid inventario | `inventoty_page.dart` — `CardInventoryProduct`, `product_form_page_detail.dart`, `build_stock_breakdown_table.dart`, `build_margin_matrix.dart`, `StackFit.expand`, `LayoutBuilder` + `crossAxisCount`. |
| Venta + saldo | `sales_firestore_service.dart` — `saveSale(SaveSaleParams)`, transacción stock + cuenta + docs. |
| Compra + saldo | `purchase_firestore_service.dart` — `registerPurchase`, `getPurchases`, `getPurchaseDetails`; validación de saldo. |
| Modelos compra | `purchase_models.dart` (`PurchaseModel`), `purchase_detail_model.dart` (`PurchaseDetailModel`). |
| Historial compras UI | `purchase_history_page.dart`, `purchase_history_controller.dart`, `purchase_card.dart`, `purchase_detail_sheet.dart`. |
| Selector pago + cuenta | `payment_method_account_selector.dart` (core), usa `FinancialAccountsController`. |
| Shell app / navegación | `home_page.dart`, `home_controller.dart`, `home_navigation_rail.dart`, `home_bottom_navigation_bar.dart`, `home_nav_destinations.dart`. |
| Módulo finanzas (UI) | `modules/financial/` — `financial_accounts_controller.dart`, `financial_accounts_section.dart`, diálogos, `account_chip.dart`. |
| Selector fecha (históricos) | `calendar_day_filter_picker.dart` — `pickCalendarDayForFilter`. |
| DTOs persistencia | `save_sale_params.dart`, `register_purchase_params.dart`. |
| Historial ventas (modelo + UI + query) | `sales_models.dart` (`SaleModel`), `history_sales_page.dart`, `history_sales_list.dart`, `history_sale_card.dart`, `history_daily_summary_banner.dart`, `HistoryController`, `SalesRepository.getSales` / `getSalesToday`, `sales_firestore_service.getSales`. |
| Finanzas | `financial_firestore_service.dart` (streams de mapas), `financial_repository.dart`, `modules/financial/*` (controller + sección + widgets). |
| Auth rutas | `auth_middleware.dart`, `auth_repository.dart`. |

**DoD módulo financiero (objetivo):** venta/compra no confirman sin actualización coherente de saldo; historial de docs con cuenta; panel refleja saldos alineados con operaciones reales. **Estado:** cumplido en escritura transaccional; pendiente reporting agregado.

---

## 📋 Backlog accionable (tareas abiertas)

Marcar en este mismo documento al completar (`[x]` / `[ ]`).

### Prioridad alta

- [x] Campos y UI de costo/margen en producto: **`costPerBoxCOP`**, **`targetMarginPercentAmbient`** / **`targetMarginPercentCold`**, sugerencias en **`BuildPriceMatrix`** (`costo / (1 − %/100)`, margen sobre precio). Tabla **`BuildMarginMatrix`**. Pendiente: reportes agregados.
- [x] Integrar `current_balance` en la escritura de venta (transacción unificada).
- [x] Integrar `current_balance` en la escritura de compra (transacción unificada).
- [ ] Módulo deudas/fiados (modelos, servicio, repositorio, UI, opción en venta).
- [ ] Estandarizar try/catch + `FailureMapper` en todos los servicios que falten; mensajes UI uniformes.

### Prioridad media

- [ ] Anulación de ventas (`cancelSale`, stock, auditoría + saldo).
- [ ] Reportes utilidad neta y uso de descuento en métricas.
- [ ] Validación estricta cuenta tipo caja vs banco según método de pago.
- [ ] Agregados del día / conciliación desde `sales` y `purchases`.
- [x] Pantalla historial de compras (`PurchaseHistoryPage` + controller + detalle en bottom sheet); crear índice Firestore si la query por día lo exige.

### Prioridad baja

- [ ] Dashboard ejecutivo, export PDF/CSV, roles dueño/ayudante.
- [ ] Tests stock/moneda; revisión de índices Firestore para históricos.
- [ ] `toFirestore` en `FinancialAccountModel` si se edita cuenta desde cliente sin servicio dedicado.
- [ ] Ledger `financial_movements` solo si aparecen ajustes sin venta/compra.

### Ya cubierto (no reabrir como tarea nueva)

Auth base, `AppFailure`/`FailureMapper`, Logger, StockMovement, descuento venta, catálogo cuentas con total y baja+transferencia, trazabilidad pago en venta/compra (códigos + etiquetas), `CustomDropdownHideUnderline`, `LayoutService` (centrado inventario + métricas panel cuentas), **`PaymentMethodAccountSelector`**, **`SaveSaleParams` / `RegisterPurchaseParams`**, **`PurchaseModel` / `PurchaseDetailModel`**, **`getPurchases` / `getPurchaseDetails`**, historial compras/ventas con **filtro por día** y **`pickCalendarDayForFilter`**, **`flutter_localizations` + `initializeDateFormatting('es')` en `main`**, **`SaleModel`** con descuento y cuenta, **inventario: `CardInventoryProduct` + `product_form_page_detail` + desglose por presentación + badge reabastecer + grid uniforme**, **módulo `financial/`** separado de **`home/`**, **shell `HomePage` con rail / bottom bar responsivo**, widgets de **historial ventas** (`HistorySaleCard`, lista, banner día) y **compras** (tarjetas, carrito/resumen en flujo de registro), **`FinancialFirestoreService.watchActiveAccounts` → mapas**, documentación `///` en capas tocadas.

---

## 🧭 Criterios técnicos vigentes

- Lista completa y límites orientativos por archivo: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).
- Comentarios `///` en métodos públicos de services, repositories, models y controllers (especialmente stock y transacciones).
- Moneda con **`.toCOP`**; modelos con `fromFirestore` / `fromMap` según capa.
- Controllers sin Firebase directo; lógica Firestore en services.
- Servicios de lectura masiva pueden devolver `Map<String, dynamic>` con `id`; repositorio mapea a modelos.

---

## 🎯 Objetivo operativo

App estable, trazable y auditable para el día a día: inventario consistente (unidades y vista por caja/sixpack/unidad), ventas y compras seguras con saldos alineados, visibilidad financiera en panel de cuentas y datos listos para reportes futuros.
