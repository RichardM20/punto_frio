# 📘 CONTEXTO DEL PROYECTO — inventario productos

**Documento principal** de contexto funcional, estado implementado/pendiente y backlog. Actualizarlo cuando cambie el producto o las prioridades.

**Normativa de ingeniería** (capas, carpetas incl. `lib/data/mappers/`, checklist de módulos, convenciones `.toCOP` / `fromFirestore`, límites por archivo, `///`): **solo** en [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md). Este archivo **no** repite esas reglas para evitar divergencias.

**Última revisión:** julio de 2026 (v2.8.1+37 — CMV histórico en ventas/fiados y Semana a semana, PDFs en segundo plano y extractos trimestrales estables).

**Módulo cobra diarios:** [`docs/MODULE_DAILY_LENDING.md`](docs/MODULE_DAILY_LENDING.md) — préstamos con interés **por cuota** sobre capital prestado, plazo = número de cuotas (tope 366 por límite de transacción Firestore), modos «Por porcentaje» / «Sin porcentaje», desembolso en cuenta, abonos libres con recalculo, PDF de estado de cuenta con tabla unificada cuotas+abonos+saldo decreciente, y alcance por operador. Mockups Stitch: [`docs/stitch_daily_lending/README.md`](docs/stitch_daily_lending/README.md).

**Módulo cierre de caja:** [`docs/MODULE_CASH_SHIFT.md`](docs/MODULE_CASH_SHIFT.md) — turno diario, caja mayor/menor, conciliación banco, Reporte Z y reglas de calendario.

**Extractos trimestrales (PDF ventas/compras):** [`docs/MODULE_QUARTER_EXTRACTS.md`](docs/MODULE_QUARTER_EXTRACTS.md) — hub desde Inventario → Extractos; trimestre calendario T1–T4; solo cabeceras de venta/compra (sin subcolección `details`).

**Roles (dueño / ayudante):** [`docs/ROLES_AND_PERMISSIONS.md`](docs/ROLES_AND_PERMISSIONS.md) — matriz, rutas protegidas y reglas Firestore sugeridas en [`docs/firestore_rules_roles.md`](docs/firestore_rules_roles.md).

**Guía de uso para el negocio (no técnica):** [`docs/GUIA_USO_APP.txt`](docs/GUIA_USO_APP.txt) — incluye **«Semana a semana»** (§ 3.4.1). **Tests:** mantener imports acordes a la estructura modular en `lib/data/` (modelos por subcarpeta, `general/firebase_service.dart`, etc.); ejecutar `flutter test` antes de entregas. **Módulo resumen operativo:** [`docs/MODULE_WEEK_SUMMARY.md`](docs/MODULE_WEEK_SUMMARY.md).

**Roadmap futuro — pantalla de reportes / dashboard** (ventas y compras por día/semana/mes, KPIs, evolución hacia utilidad): [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md).

**Transferencias de saldo** (`balance_transfers`): implementadas; criterios y verificación en la sección *Finanzas* más abajo y en [`docs/firestore_rules_balance_transfers.md`](docs/firestore_rules_balance_transfers.md).

**Flavors, Firebase y colecciones:** Android/iOS con flavors **`prod`** y **`developer`** (IDs nativos, plist/json, inicialización por `packageName` en `main.dart`). Guía operativa única: **[`docs/FIREBASE_AND_FLAVORS.md`](docs/FIREBASE_AND_FLAVORS.md)**. El prefijo **`pruebas_`** en nombres de colección (`firebase_service.dart`) aplica **solo en flavor `developer`** (sufijo `.dev` en el id nativo o `--dart-define=APP_FLAVOR=developer`); en **prod** se usan las colecciones sin prefijo. Si en developer no hay datos, revisar documentos bajo `pruebas_*` o el flavor activo.

---

## 📝 Contexto reciente — tramos de pago, Firestore e historial

Resumen de decisiones y piezas añadidas o alineadas en este frente (para onboarding y revisiones):

- **Errores Auth y mensajes en español (UI):** `FailureMapper` normaliza fallbacks de autenticación a mensajes en español (incluye `invalid-credential` / `invalid-login-credentials`) y conserva el mensaje real de Firebase en logs técnicos vía `LoggerService` (`[FailureMapper][auth] ...`). En `CustomSnackbar`, `AuthFailure` usa título **«Autenticación»**.
- **Selector método/cuenta estable:** `PaymentMethodAccountSelector` limpia la cuenta seleccionada cuando cambia `paymentMethod` y sincroniza a `null` si la cuenta previa no pertenece al nuevo tipo (evita errores de dropdown por `initialValue` inválido).
- **Detalle de deudas — vista previa acotada:** en `DebtDetailScrollContent` se muestra un máximo de **3** ítems en **Productos fiados** y **Historial de abonos**; si hay más, se habilitan acciones **«Ver todo»** / **«Ver más»** con hojas completas.
- **Hojas completas de detalle (`debts`):** se añadió `debt_detail_all_payments_sheet.dart` para historial completo de abonos y se alineó con `debt_detail_all_lines_sheet.dart`; ambas usan `RoundedDraggableSheetShell` con botón fijo **Cerrar** en `footer`.
- **Persistencia:** los tramos de cobro/pago de ventas y compras **nuevos** se guardan en la subcolección Firestore **`payment_splits`** bajo cada doc de `sales` / `purchases` (un documento por tramo, campos alineados con `PaymentSplit.toFirestoreMap()` + **`sort_order`**). El documento **padre** deja de incluir el array `payment_splits` en escrituras nuevas; conserva **campos legacy del primer tramo** y `payment_mode` para listados y compatibilidad. Constante **`collectionNamePaymentSplits`** en `firebase_service.dart`. Documentos antiguos con array en el padre siguen leyéndose vía `PaymentSplit.listFromFirestoreData`.
- **Lectura en historial:** `SalesFirestoreService.getSalePaymentSplits` / `PurchaseFirestoreService.getPurchasePaymentSplits` (`orderBy('sort_order')`); repositorios **`getSalePaymentSplits`** / **`getPurchasePaymentSplits`** con **fallback** desde el modelo del listado si la subcolección está vacía. **`HistoryController.loadDetails(SaleModel)`** y **`PurchaseHistoryController.loadDetails(PurchaseModel)`** cargan líneas de detalle + **`paymentSplits`** reactivos para el modal/hoja.
- **Modelos de cabecera:** **`defersPaymentSplitDetail`** en `SaleModel` / `PurchaseModel` cuando `payment_mode == split` pero en el padre solo hay resumen de un tramo (mixto solo en subcolección). Tarjetas **`HistorySaleCard`** / **`PurchaseCard`** muestran *«Pago mixto · ver detalle»* en ese caso.
- **Dominio reutilizable:** `PaymentSplit.lockedTypeForSecondSplit`, `PaymentSplit.usedFinancialAccountIds` para armar el segundo tramo y exclusiones de cuenta sin duplicar lógica entre módulos.
- **UI core — alta de tramo:** **`showAddPaymentSplitDialog`** en `add_payment_split_sheet.dart` (diálogo con `AddPaymentSplitSheet`); mismo flujo en resumen de venta y compra. **`OutlinedPrimaryButton`** en `custom_botton.dart` (variante del primario con borde).
- **UI core — listas de tramos:** **`PaymentSplitCard`** + **`CardPaymentSplit`** en `payment_split_card.dart` para el carrito/resumen editable (título «Metodos de pago», botón quitar por índice). **`DetailPaymentSplitsList`** reutiliza **`CardPaymentSplit`** en modo solo lectura (sin quitar) para **`DetailSaleModal`** (monto en verde) y **`PurchaseDetailSheet`** (monto en índigo), homogeneizando tarjeta/borde/icono con el resumen de venta/compra.
- **Ventas — suma de tramos vs total:** la UI y **`PaymentSplit.validateForSale`** **no exigen** que la suma de `amount_cop` coincida con el total con descuento. **`SalesController.salePaymentsMatchTotal`** solo exige **1 o 2 tramos** (no vacío, no más de dos). Motivo: evitar bloqueo cuando el descuento se aplica después de cargar montos u otros desajustes operativos; el documento guarda `total`/`total_final` y cada cuenta se acredita con el monto del tramo informado. **Compras** siguen validando **`sum(amount_cop) == total_cost`** en **`validateForPurchase`** y en la UI (`purchasePaymentsMatchTotal`).
- **Modal alta de tramo (`showAddPaymentSplitDialog` / `AddPaymentSplitSheet`):** además de `lockedAccountType` y `excludedAccountIds`, acepta **`totalDueCop`**, **`totalDueLabel`** (p. ej. «Total a cobrar» / «Total a pagar») y **`alreadyAllocatedCop`** (suma de tramos ya en el borrador). Muestra bloque de referencia, y si hay monto previo: «Ya en otros métodos» y «Restante sugerido»; **prellena** el campo monto con el restante (o el total en el primer tramo).
- **Historial comercial — filtro por periodo (día / semana / mes):** pantallas **`HistoryPage`** (ventas) y **`PurchaseHistoryPage`** (compras) usan **`PeriodSelector`** (`lib/core/widgets/filters/period_selector.dart`) en **`HistoryDailySummaryBanner`** y **`SummaryBanner`**. Los controladores **`HistoryController`** y **`PurchaseHistoryController`** guardan el rango activo en **`selectedRange`** (`DateTimeRange` con **fin exclusivo**, misma convención que **`initialDayRange()`** en `supplier_period_range_utils.dart`) y recargan con **`loadSalesForRange`** / **`loadPurchasesForRange`**. Repositorios **`SalesRepository.getSales`** y **`PurchaseRepository.getPurchases`** reciben **`startInclusive`** y **`endExclusive`**; servicios **`SalesFirestoreService.getSales`** y **`PurchaseFirestoreService.getPurchases`** consultan Firestore con `where` sobre el campo **`date`** en **[inicio, fin)** y **`orderBy('date', descending: true)`**. El total mostrado en el banner es la suma de las transacciones listadas en ese rango (no solo un día, salvo que el periodo sea «Día»). **Historial ventas — filtro por categoría:** chips (**Todas**, preview del catálogo, **Ver más** → bottom sheet), filtro por líneas del periodo, snapshot `category_id` en detalle al guardar venta. Ver [`docs/modulo_productos/ESTADO_Y_PENDIENTES.md`](docs/modulo_productos/ESTADO_Y_PENDIENTES.md).
- **Historial — hojas de detalle de venta/compra:** **`RoundedDraggableSheetShell`** + **`SheetDragHandle`** (`rounded_draggable_sheet_shell.dart`): márgenes, esquinas redondeadas, barrita superior, **título fijo** y cuerpo en **`Expanded`** con scroll. **`DetailSaleModal`** y **`PurchaseDetailSheet`** usan este shell, **`CustomScrollView`** + **`DocumentLineDetailCard`**; apertura con **`Get.bottomSheet`** `isScrollControlled: true` y **`backgroundColor: Colors.transparent`** (`history_sale_card` / `purchase_card`). Pie **Cerrar** con **`OutlinedPrimaryButton`** y **`clearDetails()`** en ambos controladores de historial. El resumen de **compra en curso** (**`DetailSumaryCart`**, desde **`PurchaseReviewSummaryBar`**) reutiliza el mismo shell y `transparent`; el **footer** incluye además total COP, **CARGAR AL INVENTARIO** y **Cerrar** (detalle en sección *Promedio ponderado*).
- **Modelos de línea de detalle (historial):** **`SaleDetailModel`** y **`PurchaseDetailModel`** exponen **`presentationLabel`** (`UnitType`), **`temperatureDisplayLabel`** (`Temperature.label`), **`historyDetailMetaLine`** (frases explícitas: presentación, temperatura, cantidad en presentación, impacto en inventario). **`DocumentLineDetailCard`** (`document_line_detail_card.dart`) muestra nombre + monto y parte **`metaLine`** por el separador **` · `** en **chips** (`_DetailMetaChip`). **`HistoryDetailSectionTitle`** para títulos de sección dentro del scroll (p. ej. productos).
- **Layout resumen venta (`SalesSummary`):** las listas van con **`ListView.builder(shrinkWrap: true, physics: NeverScrollableScrollPhysics())`** dentro del **`SingleChildScrollView`** — **no** usar **`Expanded`** / **`Flexible`** como hijo directo de un **`Column`** dentro de scroll sin altura acotada (evita asserts del render tree).
- **Resumen compra (`DetailSumaryCart`):** bottom sheet con **`RoundedDraggableSheetShell`** (título fijo «Resumen de compra», **`CustomScrollView`** en el cuerpo, pie fijo con total COP, **CARGAR AL INVENTARIO** y **Cerrar**). Se abre desde **`PurchaseReviewSummaryBar`** con **`Get.bottomSheet`** (`isScrollControlled: true`, **`backgroundColor: Colors.transparent`**). **Proveedor obligatorio** (`PurchaseSupplierBlock`, patrón deudor/fiados): buscador + alta rápida; al confirmar se persiste `supplier_id` / `supplier_name` en `purchases` y movimiento **`new_debt`** atómico (sin segundo débito en cuentas; el egreso sigue siendo solo los tramos de pago). Líneas del carrito editables desde el resumen (`openEditPurchaseLineSheet`). Extracto trimestral de compras PDF incluye columna **Proveedor** por transacción.
- **Fiados — confirmación previa al alta de deuda:** en **`CreateDebtSummaryBar`** el botón **Confirmar** abre `CustomAlertDialog` antes de persistir. El modal muestra deudor, líneas (producto/presentación/cantidad/unidades a descontar/total), impacto de inventario por producto (`stock actual -> proyectado`), total de unidades a descontar y total COP; solo tras confirmar ejecuta `submitDebt`. El preview de inventario se centralizó en **`StockMovementService.buildStockPreview`** con DTO **`ProductStockPreview`**; contenido del modal en **`CreateDebtConfirmationDialogContent`**.
- **Código de barras en productos:** campo opcional `barcode` en cada ítem de `sale_presentations[]`; alta/edición en **`AddPresentationSheet`** (escáner en móvil, **`BarcodeScannerSheet`** + overlay **`BarcodeScannerViewfinderOverlay`**: recuadro guía, scrim y esquinas). Lookup ventas: **`findPresentationByBarcode`** en `presentation_barcode_lookup.dart` (producto + presentación). **Alta rápida** (`resolveQuickSaleLineAdd` / `resolveQuickSaleLineAddForPresentation`): solo si hay **una** presentación vendible; con varias, escáner o búsqueda abren **`AddSaleLineSheet`** con presentación preseleccionada; en dual, al elegir temperatura con presentación ya fijada, confirma sin paso intermedio si el precio existe. Web: sin escáner al configurar/vender (preparado para lector USB futuro).
- **Ventas — atajos inteligentes (jul 2026):** chips **«Más vendidos esta semana»** (top 5 por `units_deducted`, debajo del buscador) y **«Últimos vendidos hoy»** en carrito vacío. Cache **local-first** (`SalesShortcutLocalStorage` / prefs); respaldo Firestore `sales_shortcuts/{userId}/weekly|daily`; fallback a historial de ventas si no hay cache. **`SalesShortcutRepository`** + actualización incremental en **`confirmSale`**. Doc: [`docs/MODULE_SALES_INLINE.md`](docs/MODULE_SALES_INLINE.md).
- **Ventas — pantalla inline:** **`SalesPage`** elimina la grilla de productos; búsqueda por nombre (**`SalesProductLookupField`** + **`SalesProductSearchDropfield`**: `RawAutocomplete`, panel flotante estilo selector de deudores, botón **+** por fila, máx. 8 resultados, filtro con `productsForAutocompleteOptions`) y escáner (móvil) abren **`AddSaleLineSheet`**. **Reinicio del buscador** al elegir producto: **`SalesController.resetProductSearch()`** + **`saleSearchFieldEpoch`** (recrea el dropfield post-frame; jun 2026; detalle en [`docs/MODULE_SALES_INLINE.md`](docs/MODULE_SALES_INLINE.md)). Carrito (**`SalesCartSection`**) y checkout (**`SalesCheckoutSection`**: pagos, descuento, total) visibles en la página; pie fijo **`SalesConfirmBar`** con campo informativo **«Pagó con»** / vuelto (**`SalesCashChangeBlock`**, no persiste; **`sales_cash_change.dart`**) (**`SalesConfirmBarEntrance`**: entrada con delay). Estado vacío: **`SalesEmptyCartPrompt`** con **`AnimatedSwitcher`** al primer ítem. Animaciones: **`SalesCartItemEntrance`** (fade + slide escalonado por índice), transición vacío ↔ scroll en **`sales_page_content_transition.dart`**. **`SalesSummary`** sigue como sheet reutilizable componiendo las mismas secciones. Detalle: [`docs/MODULE_SALES_INLINE.md`](docs/MODULE_SALES_INLINE.md).
- **PDF catálogo de precios (Productos):** **`exportProductSalePricesPdf`** / **`buildProductSalePricesCatalogData`** incluyen solo productos con **`stockUnits > 1`** y precios de venta configurados (sin costos ni cantidades). Banner **`ProductsInventoryValueBanner`**: Compartir/Descargar catálogo. Ayuda in-app y guía alineadas (v2.4.1).
- **Sheet presentación — precios y stock (v2.4.1):** **`AddPresentationPricingCard`** calcula **MARGEN EST.** en vivo al editar precio (`ListenableBuilder` + `estimatedMarginPercentLabel`); **`_onPriceChanged`** / **`_onConversionFactorChanged`** en **`AddPresentationSheet`** separan flujos precio→margen vs factor→margen. **`hydratePresentationStockFromTotal`**: conserva cantidades por presentación solo si su suma coincide con `stockUnits`; si no (p. ej. stock cambió por ventas/compras), redistribuye de mayor a menor factor. **`CompactNumericField`**: `TextInputAction.done` y cierre de teclado al terminar edición.
- **Historial ventas — filtros ampliados:** **`CustomFiltersSheet`** añade **tipo de cuenta** (efectivo / banco / mixto) y **ayudante** (solo dueño: Todos + dueño + ayudantes vía `UserFirestoreService.fetchAssistantsForOwner`). **`HistoryController`** filtra por `user_name` y clasifica tramos con **`sales_history_report_filters.dart`**. `SaleModel` expone `userName` y `parentPaymentSplits` (fallback legacy).

### Cobra diarios — refinamiento v2.6.1 (jun 2026)

- **Cálculo único por cuota:** `DailyLoanCalculator.interestPerInstallmentCop` — interés = `% × capital prestado` en **cada** cuota; capital = reparto uniforme. Eliminado selector Fijo/Variable en creación; legacy `variable` en Firestore sigue en `registerPayment`.
- **Plazo = cuotas:** un campo (días/semanas/meses); N unidades → N cuotas (sin input «número de cuotas»).
- **Formulario:** «Por porcentaje» (capital + %) vs «Sin porcentaje» (total a cobrar, sin campo %, interés 0). Cuenta de desembolso preseleccionada (`CreateLoanController` + stream de cuentas).
- **Detalle / abonos:** `LoanDetailLoadingView`, cuota sugerida (`daily_loan_installment_utils`), abonos libres con recalculo persistido de cuotas pendientes, cierre automático al saldar, botones **Pagar cuota** y **Pagar préstamo** en detalle, PDF en tarjeta de resumen (no en AppBar).
- **Límite de volumen:** `maxInstallmentCount = 366` en `DailyLendingFirestoreService` — evita transacciones Firestore >500 escrituras al crear o recalcular cuotas.
- **Listado:** búsqueda de deudores por nombre/teléfono/dirección.
- **Inputs core:** `PriceInputField` y `CustomDropdownHideUnderline` alineados a `AppDesignColors.surface` como `CustomTextField`.
- **Tests:** `daily_loan_calculator_test.dart`, `daily_loan_installment_utils_test.dart`, `daily_lending_register_payment_fake_firestore_test.dart`, `daily_lending_stress_fake_firestore_test.dart`. Doc funcional: [`docs/MODULE_DAILY_LENDING.md`](docs/MODULE_DAILY_LENDING.md).

### Promedio ponderado al comprar, precios y vista previa (implementado)

- **Dominio:** `lib/data/models/inventory/weighted_average_pricing.dart` — `weightedBaseUnitCostCop`, `maybeWeightedPricingAfterPurchase`; **`kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices`** (500 COP): solo escribe `sale_presentations` si `|Δ costo referencia| ≥` umbral y el **switch por producto** en la vista previa lo permite; persiste **`cost_per_base_unit_cop`** + **`cost_reference_input_cop`** cuando el promedio difiere (**disparador B**). Lectura tolerante de `costPerBoxCOP` legacy.
- **Vista previa (DTO):** `purchase_weighted_preview.dart` — `PurchaseWeightedPreviewRow`, `PurchaseWeightedPreviewRetailEffect`, `buildWeightedPurchasePreview` (mismas reglas que servidor para estimación local; mapa opcional `applyRetailPricesByProductId` por `productId`).
- **Contrato compra:** `RegisterPurchaseParams` — `applyWeightedRetailPricesByProductId` (ausente por id → `true`), `weightedMinCostPerBoxDeltaCopForRetailPrices`; `RegisterPurchaseResult` — `recalculatedPriceProductNames`, `updatedWeightedCostOnlyProductNames` (snackbar post-confirmación).
- **Agregación por SKU en el ticket:** `StockMovementService.aggregatePurchaseLineTotalsByProduct` (unidades + COP de línea antes de un solo `update` por producto).
- **Firestore:** `PurchaseFirestoreService.registerPurchase` — lectura de productos únicos **antes** de escrituras; `update` con `stockUnits` + opcional `cost_per_base_unit_cop` / `cost_reference_input_cop` / `sale_presentations`.
- **Controller:** `PurchaseController` — `computeWeightedPurchasePreview()` mezcla **`InventoryController.products`** (stock/costo en vivo) con carrito; **`applyWeightedRetailPricesByProductId`** (GetX `RxMap`) guarda el switch por `productId` para la confirmación.
- **UI resumen compra (`DetailSumaryCart` + scroll):** líneas del carrito, métodos de pago y **`PurchaseWeightedPreviewSection`** (tarjeta «Costo y precios al confirmar»): resumen global, lista solo de productos con **cambio de costo**; **switch por fila** «actualizar precios de venta» (texto de ayuda con umbral 500 COP); tocar nombre o flecha abre **`showPurchaseWeightedPreviewProductDialog`**; pie de tarjeta con cantidad de productos del carrito **sin** cambio de costo. Total y confirmación van en el **footer** del shell (fijos al hacer scroll).
- **Modal de detalle:** `showPurchaseWeightedPreviewProductDialog` en `purchase_weighted_preview_section.dart` — cabecera con nombre + **etiquetas** de tendencia (**Costo:** sube / baja / igual; **Precios:** suben / bajan / mixtos / igual / sin cambio); cuerpo con stock, línea de costo referencia, texto de efecto; **tabla** Presentación × canal con columnas **Actual** y **Nuevo** (`.toCOP`) cuando hay recálculo en `sale_presentations`.
- **Tests:** `test/weighted_average_pricing_test.dart`, `test/purchase_weighted_preview_test.dart`.
- **Evolutivo pendiente:** flag por producto «precios bloqueados»; umbral COP editable desde ajustes (hoy constante en código).

---

### Design system centralizado y refactoring UI v2.0 (implementado)

- **`AppDesignColors`** (`lib/core/theme/app_design_colors.dart`): fuente única de colores de marca, semánticos, neutrales y de variación. Se expandió con 15+ tokens nuevos (`primaryDark`, `primarySurface`, `secondary`, `onSecondary`, `onSurfaceVariant`, `background`, `surface`, `borderSubtle`, `divider`, `successSurface`, `error`, `onError`, `errorSurface`, `warning`, `warningSurface`, `variationColdBorder`, `variationAmbientBorder`). Prohibido usar `Colors.indigo.*`, `Colors.blue.*`, `Color(0xFF...)` de marca o `theme.colorScheme` directamente.
- **`AppDesignTextStyles`** (`lib/core/theme/app_deding_text_styles.dart`): estilos de texto reutilizables con familias Inter/Manrope. Métodos estáticos con color override opcional (`boldInter14`, `regularInter12`, `extraBoldInter14`).
- **`AppTheme`** (`lib/core/theme/app_theme.dart`): `ThemeData` centralizado (`AppTheme.light`) construido exclusivamente con `AppDesignColors`. Reemplazó el tema inline en `main.dart`.
- **Migración masiva:** se reemplazaron ~55 colores hardcodeados de marca (indigo/blue/red/green/hex) y todas las referencias `theme.colorScheme` en ~100 archivos por tokens de `AppDesignColors`.
- **`CustomDropdownHideUnderline`:** menú desplegable con `dropdownColor: surface`, texto `onSurface`, resaltado `primaryExtraLight` (hover/foco); bordes `outlineVariant` / `primary` al enfocar.
- **Tarjeta de producto (`CardInventoryProduct`):** rediseñada con design system; separada en 4 archivos (`card_inventory_product.dart`, `card_product_header.dart`, `card_product_stock_row.dart`, `card_product_price_section.dart`) siguiendo la regla `ui-file-splitting.mdc`.
- **Regla `ui-file-splitting.mdc`:** nueva regla que limita a ≤3 clases y ≤2 funciones top-level por archivo de UI; fuerza extracción a `widgets/` o `utils/` del módulo.
- **Documentación actualizada:** `ARCHITECTURE.md`, `.cursorrules`, `ui-custom-widgets-reuse.mdc` incluyen las reglas obligatorias del design system.

## 🎯 Objetivo evolutivo

Evolucionar la app de inventario y ventas hacia operación diaria robusta, control financiero, trazabilidad de stock e inteligencia de márgenes. Prioridad inmediata: reportes/dashboard y pulido de fiados/reglas en nube donde aplique.

---

## 🎯 Esencia del producto

Aplicación de gestión para un negocio de bebidas:

- Registro y edición de productos; inventario en **unidades reales** (`stockUnits`).
- Ventas por presentación (unidad / sixpack / caja) y temperatura; **descuento por venta** en COP.
- Historial por fecha con detalle; compras/surtido con costo y entrada de stock.
- **Alerta de reabastecimiento:** `ProductModel.needsRestock` — si `minimumThreshold > 0` usa `isStockLow()` respecto a ese umbral; si el umbral es 0, mantiene criterio legacy `stockUnits < 12`. En UI: borde rojo en la tarjeta + etiqueta **REABASTECER** arriba a la derecha; el grid muestra desglose **caja / sixpack (6 u.) / unidad** según **`unitsPerBox`** del producto además del total en unidades.
- **Cuentas financieras** (`financial_accounts`): catálogo en panel **Inventario** (y contexto **Productos** vía home) — alta, listado en vivo, **total en cuentas activas**, **ingreso de saldo externo** con nota obligatoria (UI «Recargar cuenta» / historial de ingresos, colección `account_balance_credits`), **transferencia de saldo entre cuentas activas** (UI «Transferir saldo» / historial «Historial», colección `balance_transfers`, transacción atómica saldos + registro), baja con **transferencia transaccional** del saldo a otra cuenta (`deactivateAccount` → origen en 0, `is_active: false`).
- Ventas y compras guardan **pago** en Firestore: subcolección **`payment_splits`** bajo cada documento (un doc por tramo, `sort_order`; escritura nueva) más campos **legacy del primer tramo** en el padre (`payment_method`, `financial_account_*`, `payment_mode`). Documentos antiguos pueden seguir trayendo el array `payment_splits` en el padre; el historial fusiona subcolección + fallback. Mixto = **efectivo + banco**, cuentas distintas. En **compra**, la suma de tramos debe coincidir con el costo total; en **venta**, la app permite confirmar sin exigir esa igualdad (ver contexto reciente). `current_balance` se actualiza **por cuenta** en la **misma transacción** que el stock.
- UI pensada para **web**: `LayoutService.maxContentWidth`, métricas `financialAccountsLayoutForWidth` / `FinancialAccountsLayoutMetrics` para el panel de cuentas (`Wrap` vs carrusel, padding); `CustomDropdownHideUnderline` donde aplique; **`AddPaymentSplitSheet`** para añadir tramos en resumen de venta/compra. Tarjetas de inventario usan **`StackFit.expand`** para que todas las celdas del grid tengan el mismo ancho visual.
- **Shell principal (`HomePage`):** cuatro destinos — **Inventario** (panel de cuentas + acciones rápidas **Deudores** / **Proveedores** / **Gastos** / **Semana a semana**), **Productos** (listado/grid + búsqueda por nombre en `ProductsPage`), Ventas, Compras. Con ancho **> 600 px** se usa **`HomeNavigationRail`** + contenido; con **≤ 600 px** solo el cuerpo y **`HomeBottomNavigationBar`**. Destinos centralizados en **`home_nav_destinations.dart`**. **Ayuda in-app:** módulo **`help/`** — pantalla **`HelpPage`** (`Routes.HELP`), acceso desde icono **?** en el `leading` de **`InventoryPage`**; catálogo estático **`kHelpArticles`** + búsqueda **`filterHelpArticles`** + chips por **`HelpCategory`**; ilustraciones en `assets/help/` (miniatura + diálogo **`InteractiveViewer`**); doc [`docs/MODULE_HELP.md`](docs/MODULE_HELP.md); guía [`docs/GUIA_USO_APP.txt`](docs/GUIA_USO_APP.txt) §2.7. **Novedades de versión:** modal al entrar (**`ReleaseNotesService`**, una vez por `X.Y.Z+build` vía prefs `last_seen_release_notes_version`); historial en **`ReleaseNotesHistoryPage`** desde **`AppReleaseNotes.catalogSortedDesc`** (catálogo embebido, sin JSON local; orden más reciente primero; badge **Versión actual** + cabecera con conteo); ver [`docs/RELEASE_NOTES.md`](docs/RELEASE_NOTES.md), [`docs/MODULE_RELEASE_NOTES.md`](docs/MODULE_RELEASE_NOTES.md).
- **Módulo `financial/`** (separado de `home/`): controlador de cuentas, sección en inventario/productos, diálogos de alta/baja y **`AccountChip`**. **Módulo `account_balance_credit/`**: **`AccountBalanceCreditPage`**, historial **`AccountBalanceCreditHistoryPage`**, **`AccountBalanceCreditCard`**; rutas **`Routes.ACCOUNT_BALANCE_CREDIT`** / **`Routes.ACCOUNT_BALANCE_CREDIT_HISTORY`**. **Módulo `balance_transfer/`**: formulario **`BalanceTransferPage`**, historial **`BalanceTransferHistoryPage`**, **`TransferCard`**, controladores **`BalanceTransferController`** / **`BalanceTransferHistoryController`**; rutas **`Routes.BALANCE_TRANSFER`** y **`Routes.BALANCE_TRANSFER_HISTORY`**. **Bindings** GetX en **`lib/core/bindings.dart`**: **`AccountBalanceCreditBinding`**, **`AccountBalanceCreditHistoryBinding`**, **`BalanceTransferBinding`**, **`BalanceTransferHistoryBinding`** (y helper `_ensureFinancialDependenciesForBalanceTransfer`), **`WeekSummaryBinding`**, alineado con [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) (bindings en `core/`). En **core**, **`PaymentMethodAccountSelector`** unifica método de pago (`AccountType`) + cuenta filtrada por tipo para resúmenes de venta y compra; en transferencias se usa **`CustomDropdownHideUnderline`** sobre todas las cuentas activas (fase 1 del roadmap: cualquier par activo).
- **Módulo `week_summary/`** (resumen «Semana a semana»): documentación consolidada [**`docs/MODULE_WEEK_SUMMARY.md`**](docs/MODULE_WEEK_SUMMARY.md). UI con **`CustomScaffold`** (`bodyMobile` grid 2 cols + `bodyWeb` estilo Stitch); KPIs compactos con modal `?`; snapshot **me deben** solo monto; **Recaudar** / **Reinvertir** con filtro **Mes**; historial en **`OwnerProfitDispositionHistoryPage`**. Capas: **`WeekSummaryController`** → **`WeekSummaryRepository`** + **`WeekSummaryComposer`** / **`week_summary_math`**; **`FinancialRepository`** → **`FinancialFirestoreService`**. Tests: **`test/week_summary_math_and_composer_test.dart`**, **`test/owner_profit_disposition_fake_firestore_test.dart`**. Reglas: [`docs/firestore_rules_owner_profit_disposition.md`](docs/firestore_rules_owner_profit_disposition.md). Roadmap: [`docs/sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md`](docs/sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md).
- **Módulo `inventory_period/`** (arqueo de inventario): [**`docs/MODULE_INVENTORY_PERIOD.md`**](docs/MODULE_INVENTORY_PERIOD.md). **Arqueo instantáneo (un solo paso, jul 2026):** al entrar se abre el conteo físico (`InventoryPeriodProductCountPage`, ruta **`Routes.INVENTORY_PERIOD_COUNT`**), precargado con el stock actual de la app (**EN APP** fijo) para que el usuario ingrese lo que tiene **FÍSICO**. Al **Guardar arqueo** (`submitInstantCount` → `performInstantCount` → `saveInstantCount`, `WriteBatch`) se persiste un arqueo **cerrado** (`is_instant_count: true`, `opened_at == closed_at`) y se **actualiza `products.stockUnits` al conteo físico** (no registra ventas). Mapeo: `opening = stock app`, `purchased = 0`, `closing = físico` ⇒ `inferredSold = enApp − físico` (faltante; `closing > opening` = sobrante/anomalía). Resumen: **diferencias por producto** (`InventoryPeriodDifferencesSection`) + KPIs económicos del faltante (unidades faltantes, valor a venta, costo, margen). Permiso **`view_inventory_period`**. Colección **`inventory_periods`** + subcolección **`lines`**. Tests: **`test/inventory_period_*`** (incl. `saveInstantCount`). Reglas: [`docs/firestore_rules_inventory_periods.md`](docs/firestore_rules_inventory_periods.md).

---

## 🔄 Flujo funcional principal

- **Inventario** (`InventoryPage`): título del AppBar configurable (**`business_display_name`** en `users/{dueño}` vía **`BusinessBrandingService`**; fallback «Inventario de Cervezas»); edición en **`BusinessSettingsPage`** (`Routes.BUSINESS_SETTINGS`, acción **Configuración** en Otras acciones, solo dueño): nombre del negocio y recordatorio de cierre de caja (guardado conjunto); icono **Ayuda** (`Routes.HELP`); panel **Cuentas** (saldos, transferencias, historial, nueva cuenta); **`InventoryQuickActionsGroup`** con catálogo en **`inventory_home_quick_actions.dart`** — **Acciones rápidas** (Deudores, cierre, semana, producto) y **Otras acciones** (proveedores, gastos, extractos trimestrales, ayudantes, cobra diario, configuración) según permisos; navegación a **`DebtsPage`**, **`Routes.SUPPLIERS`**, **`Routes.OPERATIONAL_EXPENSES`**, **`Routes.WEEK_SUMMARY`**, **`Routes.QUARTER_EXTRACTS`**, etc. (resumen por periodo, disposición mensual del dueño e historial; ver [`docs/MODULE_WEEK_SUMMARY.md`](docs/MODULE_WEEK_SUMMARY.md) y [`docs/sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md`](docs/sem_to_sem_docs/ROADMAP_SEMANA_SEMANA.md)). **Extractos trimestrales:** [`docs/MODULE_QUARTER_EXTRACTS.md`](docs/MODULE_QUARTER_EXTRACTS.md). **Productos** (`ProductsPage`): grid de `CardInventoryProduct`, filtro por nombre; **export PDF** de lista de precios de venta al cliente (todos los productos del inventario, presentación × fría/caliente/precio único; sin costos ni stock) vía **`exportProductSalePricesPdf`** + **`ProductSalePricesPdfBuilder`** (misma entrega web/móvil que fiados: **`deliverPdfBytes`**); FAB **Añadir producto** → **`openConfigureProductPage`** (flujo principal); tap en tarjeta: configurable → editar configurable, legacy → **`ProductFormPage`**.
- Venta: dropfield de producto o escáner (móvil) → **`AddSaleLineSheet`** → carrito y checkout **inline** en **`SalesPage`** (**`SalesCartSection`** + **`SalesCheckoutSection`** + pie **`SalesConfirmBar`**); **uno o dos métodos de pago**, descuento → persistencia (`SaveSaleParams` con `List<PaymentSplit>`) y descuento de stock + acreditación en **una o dos cuentas** en **una transacción**.
- Compra: ítems con costo → **uno o dos tramos de pago** → registro (`RegisterPurchaseParams` con `payment_splits`), suma de stock y débito en **una transacción** (rechazo si saldo insuficiente **en la cuenta de cada tramo**).
- Historial de ventas: pantalla **`HistoryPage`** con **`PeriodSelector`** (Día / Semana / Mes) + filtros en **`CustomFiltersSheet`** (periodo, categoría, **tipo de cuenta**, **ayudante** si dueño) + total del periodo en **`HistoryDailySummaryBanner`**, estado **`HistoryController.selectedRange`**, **`loadSalesForRange`**, pull-to-refresh, detalle en pantalla dedicada (`SaleDetailPage`). `SaleModel` incluye `userName`, `totalCostCop` (CMV histórico; null en documentos legacy), tramos resumidos en padre (`parentPaymentSplits`), `defersPaymentSplitDetail` si el mixto está solo en subcolección, y compatibilidad con array legacy.
- Historial de compras: pantalla **`PurchaseHistoryPage`**, mismo patrón de periodo en **`SummaryBanner`** (**`PurchaseHistoryController.selectedRange`**, **`loadPurchasesForRange`**); **`PurchaseDetailSheet`** (mismo shell que ventas) carga **Pago** con `getPurchasePaymentSplits` + fallback de `PurchaseModel`; líneas con **`PurchaseDetailModel.historyDetailMetaLine`**. **`PurchaseHistoryController.clearDetails()`** al cerrar. Repositorio: `getPurchases` (por rango), `getPurchaseDetails`, `getPurchasePaymentSplits`.
- **Lectura masiva compras/ventas por rango:** queries con `user_id`, `where` en `date` (**[inicio, fin)**) + `orderBy` en `date` pueden requerir **índice compuesto** en consola Firebase.

---

## 🏗️ Stack y arquitectura

- **Stack:** Flutter 3.x, GetX (estado y rutas), Firebase Auth + Firestore.
- **Inyección:** `lib/core/bindings.dart` (`MainBindings`, `InventoryBinding`, …).
- **CI:** cada push a `main` (y ejecución manual) dispara **GitHub Actions**: APK release **prod** → **Firebase App Distribution** (`.github/workflows/android-firebase-app-distribution.yml`) y **web** → **Firebase Hosting** (`.github/workflows/firebase-hosting-web.yml`). Configuración de secretos/variables e IAM: [`docs/FIREBASE_AND_FLAVORS.md`](docs/FIREBASE_AND_FLAVORS.md).

Tabla de capas, flujo `Controller → Repository → Service → Firestore`, convenciones de nombre, errores/transacciones, carpeta `mappers/`, checklist de nuevos módulos y demás criterios técnicos: **[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)** (no duplicados en este documento).

---

## 📦 Reglas de datos (inventario y ventas)

- Stock en unidades base; multiplicadores de presentación: unidad **1**, sixpack **6** (fijo en dominio), caja **`effectiveUnitsPerBox`** del producto (Firestore `unitsPerBox`; ausente o inválido → **24**; rango almacenado **1..999**).
- **Costo referencial (v2):** `cost_per_base_unit_cop` (canonical), `cost_reference_template_id` + `cost_reference_input_cop` (round-trip UI). Costo por unidad para márgenes: `costPerUnitFromBox`; costo por presentación: `costCOPForPresentation`. **Ya no se persisten** `costPerBoxCOP` ni mapa `prices` en productos configurables (limpieza vía botón migración).
- **% margen objetivo (por temperatura de venta):** `targetMarginPercentAmbient`, `targetMarginPercentCold` (entero, **margen bruto sobre el precio**: `(P−costo)/P`). Precio sugerido: `P = costo / (1 − %/100)` y luego redondeo **hacia arriba** (`roundSuggestedPriceCOPUp`: bajo 1000 COP a múltiplo de 100; desde 1000 COP a múltiplo de 1000). En formulario: hints bajo cada precio y toque para aplicar.
- En UI de inventario: desglose con **`ProductModel.unitsPerBox`** (persistido en Firestore como `unitsPerBox`; ausente → 24): `stockBoxes = stockUnits ~/ effectiveUnitsPerBox`, `stockSixpacks = (stockUnits % effectiveUnitsPerBox) ~/ 6`, `stockLooseUnits = stockUnits % 6`.
- Precios dinámicos por claves (ej. `unit_fria`, `sixpack_clima`).
- **Código de barras:** campo opcional `barcode` por presentación en `sale_presentations[]`; único por tenant en validación al guardar producto.
- Venta con `discount_amount`, `subtotal_before_discount`, `total` / `total_final`, `payment_mode`, campos legacy del primer tramo y subcolección **`payment_splits`** (tramos completos en docs nuevos). Campo **`user_name`** = operador (dueño o ayudante).
- Operaciones críticas de stock atómicas vía transacciones en venta/compra.

**Colección `financial_accounts` (snake_case en Firestore):** `name`, `account_type` (`cash`|`bank`), `current_balance` (int COP), `is_active`, `is_caja_mayor` (bool; máx. una cuenta activa por negocio, efectivo o banco), `created_at`, `updated_at`.

**Colección `balance_transfers`:** registro por movimiento entre cuentas activas — `user_id`, `from_account_id`, `to_account_id`, `amount_cop`, `performed_by_name`, `created_at`, `note` (opcional), `from_account_name` / `to_account_name` (snapshot); misma transacción que los `increment` de saldo en cuentas. Reglas sugeridas: [`docs/firestore_rules_balance_transfers.md`](docs/firestore_rules_balance_transfers.md).

**Colección `account_balance_credits`:** ingreso de saldo a una cuenta sin debitar otra — `user_id`, `account_id`, `account_name`, `account_type`, `amount_cop`, `performed_by_name`, `note` (obligatoria), `created_at`; misma transacción que el `increment` en la cuenta. Reglas sugeridas: [`docs/firestore_rules_account_balance_credits.md`](docs/firestore_rules_account_balance_credits.md).

**Colección `cash_shifts` (MVP cerrado):** turnos de caja del día. **Modelo caja mayor/menor:** `operating_openings` (fondo en caja menor operativa), `bank_operating_account_id` + snapshots banco (`bank_opening_balance_cop`, conciliación al cierre); apertura transfiere fondo mayor→menor y cierre consolida contado menor→mayor vía `balance_transfers` con `shift_id`. **Reglas de calendario:** un turno nuevo solo al día siguiente del cierre normal; si el cierre fue **vencido** (turno de ayer cerrado hoy), se puede abrir el mismo día (`cash_shift_calendar_rules.dart`). Turnos legacy sin `operating_openings` siguen flujo anterior — conviene cerrar y abrir turno nuevo. **RBAC:** `canManageCashShift` (dueño y ayudante); recordatorio solo dueño. **Gate home:** `showCashShiftCloseGateDialogIfNeeded()` (turno vencido o hora del recordatorio configurada). **UI:** `CashShiftPage`, wizard cierre, Reporte Z PDF; widgets en subcarpetas por subflujo (`actions/`, `widgets/shared|open_shift|shift_open|…` — ver [`docs/MODULE_CASH_SHIFT.md`](docs/MODULE_CASH_SHIFT.md)). **Web:** AppBar «Volver» en `CustomScaffold`; apertura de turno sin queries dentro de transacción Firestore. **`shift_id`** en ventas, compras, transferencias, ingresos, gastos, abonos, pagos proveedor y retiros dueño. **Enrutamiento:** efectivo ventas→menor del turno; egresos efectivo→menor; banco→cuenta del turno (`cash_shift_account_routing.dart`). **Bloqueo:** `requireValidCashShiftForSaleLikeOperation`. Capas: `CashShiftFirestoreService` + `CashShiftLedgerService` → `CashShiftRepository` → `CashShiftController`. Ruta `Routes.CASH_SHIFT`. **Doc módulo:** [`docs/MODULE_CASH_SHIFT.md`](docs/MODULE_CASH_SHIFT.md). **Guía:** [`docs/GUIA_USO_APP.txt`](docs/GUIA_USO_APP.txt) §3.3.4; ayuda `cash_shift`. **Reglas:** [`docs/firestore_rules_cash_shifts.md`](docs/firestore_rules_cash_shifts.md). Tests: `test/cash_shift_*`, `test/cash_close_reminder_test.dart`, `test/financial_account_caja_mayor_fake_firestore_test.dart`.

**Recordatorio de cierre (fase 4):** preferencias del dueño en `users/{uid}` — `cash_close_reminder_enabled` (default `true`), `cash_close_reminder_hour` (default `22`), `cash_close_reminder_minute` (default `0`). **Móvil:** `CashCloseReminderService` (`flutter_local_notifications`) programa aviso diario si hay turno `open`; tap → `Routes.CASH_SHIFT`. **Web / inventario:** `CashShiftReminderBanner` bajo `FinancialAccountsSection` cuando hora local ≥ configurada o turno vencido. Configuración en **`BusinessSettingsPage`** (sección Caja) y también en turno abierto (`CashShiftCloseReminderCard`). Controller: `CashCloseReminderController`. Tests: `test/cash_close_reminder_test.dart`.

Documentos `sales` y `purchases`: subcolección **`payment_splits`** (mapas por tramo + `sort_order`); en el padre, `payment_mode` (`single`|`split`) y campos legacy del **primer** tramo. Arrays `payment_splits` en el padre = solo datos antiguos.

**Compras:** documento raíz con `total_cost`, detalle en subcolección reutilizando la misma convención que detalle de ventas (`collectionNameSalesDetail`); cada línea incluye `units_added` (incremento de stock).

**Compra y costo referencial:** promedio ponderado por `productId` (líneas del mismo SKU fusionadas), disparadores B/C, persistencia de `cost_per_base_unit_cop` / `sale_presentations` descritos arriba en **Promedio ponderado al comprar…**; feedback en `RegisterPurchaseResult`.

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
│   ├── utils/                  # organizados por categorías transversales: app/, formatters/, pickers/, platform/, periods/, products/
│   └── widgets/                # organizados por categorías UI transversales: cards/, inputs/, sheets/, dialogs/, buttons/, feedback/, indicators/, layout/, filters/, text/
├── data/
│   ├── mappers/                # Map→modelo sin I/O; criterio en ARCHITECTURE.md
│   ├── models/                 # organizados por módulo (auth, inventory, sales, purchase, financial, debt, supplier, operational_expenses) + general
│   ├── repositories/           # … + week_summary (WeekSummaryRepository)
│   └── services/               # … + week_summary (WeekSummaryComposer, week_summary_math)
├── modules/
│   ├── auth/
│   ├── home/                   # HomePage, HomeController, NavigationRail / BottomNav, destinos
│   ├── financial/              # FinancialAccountsController, FinancialAccountsSection, diálogos cuenta, AccountChip
│   ├── cash_shift/             # CashShiftPage; actions/ + widgets/ por subflujo; wizard, Reporte Z
│   ├── balance_transfer/         # pages (transfer + history), controllers, widgets/transfer_card.dart; bindings en core/bindings.dart
│   ├── inventory/              # inventoty_page (panel cuentas + quick actions Deudores/Proveedores/Gastos/Semana a semana + scroll; sin grid productos en esta pantalla)
│   ├── operational_expenses/   # proveedores + gastos: suppliers_*, operational_expenses_page, register_operational_expense_sheet (bottom sheet); widgets (list item, resumen, filtros periodo, movimientos, sheet registro movimiento)
│   ├── sales/                  # history_sales_page, HistoryController, carrito/resumen/historial (widgets asociados)
│   ├── purchase/               # purchase_page, purchase_history_*, PurchaseHistoryController, detail sheet, carrito/resumen, purchase_weighted_preview_section (+ modal)
│   ├── debts/                  # DebtsPage, DebtorDebtsPage, CreateDebtPage, DebtDetailPage; widgets + debt_detail/*; create_debt_dialogs (usa core ProductAutocompleteField)
│   ├── week_summary/           # Semana a semana: WeekSummaryPage, disposición dueño, historial; ver docs/MODULE_WEEK_SUMMARY.md
│   └── transactions/           # reservado (barrel mínimo; sin implementación aún)
├── firebase_options.dart
└── main.dart
```

---

## ✅ Implementado (consolidado)

### Autenticación y núcleo

- Autenticación, middleware de rutas, sesión.
- **RBAC dueño / ayudante (MVP):** rol en Firestore `users/{uid}.role` (`owner` | `assistant`); sesión local con `session_user_role` y `session_owner_user_id` (ayudante); **`businessUserId`** en repositorios = negocio del dueño (inventario/ventas/fiados compartidos, no cuenta vacía del ayudante); ayudantes con `owner_user_id` al crearlos; `RoleCapabilities` + `AuthorizationService`; `RoleMiddleware`; UI restringida para ayudante; **registro público → dueño**; **alta ayudante** (`Routes.CREATE_ASSISTANT`) vincula `owner_user_id` al dueño logueado. Reglas: [`docs/firestore_rules_roles.md`](docs/firestore_rules_roles.md) (`businessUserId()` en reglas). Ayudantes creados antes del tenant: añadir `owner_user_id` en consola o recrear cuenta.
- **Core:** `StockMovementService`, `LoggerService`, `LayoutService` (breakpoints web, métricas panel cuentas), **`pickCalendarDayForFilter`**, **`PaymentMethodAccountSelector`**, **`AddPaymentSplitSheet`** / **`showAddPaymentSplitDialog`** (total/restante sugerido), **`PaymentSplitCard`** / **`DetailPaymentSplitsList`**, **`RoundedDraggableSheetShell`** / **`SheetDragHandle`**, **`DocumentLineDetailCard`** / **`HistoryDetailSectionTitle`**, **`OutlinedPrimaryButton`**, manejo de errores centralizado (`AppFailure` / `FailureMapper`).
- **`main.dart`:** `WidgetsFlutterBinding.ensureInitialized()`, `await initializeDateFormatting('es')` (requerido para `DateFormat` con locale), dependencia **`flutter_localizations`** con `localizationsDelegates` (`GlobalMaterialLocalizations`, `GlobalWidgetsLocalizations`, `GlobalCupertinoLocalizations`), `locale` / `fallbackLocale` `es` — necesario para **`showDatePicker`** y textos Material localizados. **`ThemeData`:** `ColorScheme` con **primario índigo**, **`chipTheme.shape`** vía **`quickActionChipShape`** (`lib/core/utils/app/theme_utils.dart`) para **`ActionChip`** consistentes en panel de cuentas.

### Inventario y producto

- Listado en tiempo real, búsqueda/filtro por nombre, formulario de producto: campo **`unitsPerBox`** (1..999; por defecto 24), desglose físico caja/sixpack/unidad, matriz de precios con **sugerencias** por costo y % Caliente/fría; **`BuildPriceMatrix`** y **`BuildMarginMatrix`** escuchan también el controlador de **unidades por caja**; al cambiar el **texto** del **costo por caja** o de **cualquier % de margen** se **vacían** las celdas de precio; listeners + `onChanged`, triple snapshot de strings y `setState` del padre.
- **`ProductModel`:** `fromFirestore` / `toFirestore` con **`unitsPerBox`** (persistido en doc de producto; ausente o inválido → **24**; clamp **1..999** vía `normalizeStoredUnitsPerBox`), precios por presentación/temperatura, **`costPerBoxCOP`** (costo por **una caja** de `effectiveUnitsPerBox` unidades), **`targetMarginPercentAmbient`** / **`targetMarginPercentCold`**, **`unitsPerPresentation(UnitType)`** (caja usa `effectiveUnitsPerBox`; unidad y sixpack siguen **1** y **6**), `suggestedPriceFromCostAndMarginPercent` / `roundSuggestedPriceCOPUp` / `suggestedPriceForPresentation`, `costPerUnitFromBox`, `costCOPForPresentation` / `grossMarginCOP`, `calculateStockDiscount`, getters de stock y `needsRestock`.
- **Stock en carrito / fiados:** `CartItemModel.unitsToDeduct` y **`CreateDebtLineInput.unitsToDeduct`** (vía `toCartItemForStockValidation`) usan presentación configurable (`sale_presentations` + factor) o legacy en lectura de fiados antiguos.
- **Página inventario (`inventoty_page`):** `GridView` con `LayoutService.crossAxisCountForWidth`; tarjeta **`CardInventoryProduct`** — desglose y etiquetas de caja muestran **`effectiveUnitsPerBox`**; formulario: **`product_form_page`** / **`product_form_page_detail`**, **`BuildStockBreakdownTable`**, **`BuildPriceMatrix`**, **`BuildMarginMatrix`**.
- **Ventas (UI línea):** **`PresentationBody`** muestra **×N** en caja con **`product.effectiveUnitsPerBox`**.
- **`InventoryController`:** `lowStockProducts` filtrado por `needsRestock`.

### Ventas e historial

- Carrito, presentación/temperatura, descuento global, **lista de tramos de cobro** (modal «Agregar método de pago», máx. 2, mixto efectivo+banco), persistencia transaccional (stock + una o dos cuentas + documento + detalles).
- **`PaymentSplit`:** DTO inmutable de tramo; validación 1–2 tramos; **venta:** `validateForSale` sin exigir suma = total; **compra:** `validateForPurchase` exige suma = costo.
- **`SaveSaleParams`:** ítems, montos, usuario, **`paymentSplits`** (lista 1–2); opcional **`saleRecordedAt`** para fijar `sales.date` (p. ej. liquidación de fiado = fecha de creación de la deuda); opcional **`totalCostCop`** para CMV congelado (liquidación desde `debts.total_cost_cop`); si es null, se calcula al persistir (`sale_cost_utils.dart` → `sale_firestore_transaction_writes.dart`).
- Historial: **`HistoryController`** (`selectedRange`, **`loadSalesForRange`**, `loadSalesForDay` por compatibilidad, `refreshCurrentDay`, detalle **`loadDetails(SaleModel)`** → `paymentSplits` + líneas, **`clearDetails()`**); **`HistoryPage`** con **`PeriodSelector`** en banner, lista (**`HistorySaleCard`**: simple / mixto / *ver detalle* si `defersPaymentSplitDetail` / anomalía si &gt;2 tramos en array antiguo) y **`DetailSaleModal`** (shell redondeado, **`DetailPaymentSplitsList`**, **`SaleDetailModel.historyDetailMetaLine`** en chips).
- Carrito de venta: ítems con **`BuildCartItem`** en **`SalesCartSection`** (entrada animada). **`AddSaleLineSheet`** (hoja con tarjetas, **`openAddSaleLineSheet`** desde búsqueda/escáner) — paso temperatura («Al clima» + **Continuar** / **Cancelar**), paso presentación con precios (**`c/u`** vs **`total`**), chevron en caja y **Confirmar**; opción **Cambiar temperatura** y cierre (**X**). Widget legacy **`ListProducts`** permanece en repo pero ya no se usa en **`SalesPage`**.

### Compras

- Surtido con costo por línea, validación de ítems, **uno o dos tramos** desde resumen (misma UX que ventas).
- **`RegisterPurchaseParams`:** carrito, usuario, **`paymentSplits`**, **`applyWeightedRetailPricesByProductId`** (por `productId`; clave ausente → **`true`**, es decir sí recalcular precios si reglas y umbral lo permiten).
- **`PurchaseFirestoreService.registerPurchase`:** transacción con saldo **por tramo**, lectura de productos únicos del carrito, **un** `update` por producto (`stockUnits` + opcional `cost_per_base_unit_cop`/`cost_reference_input_cop`/`sale_presentations` si aplica promedio ponderado), decrementos de `current_balance` por cuenta, tramos en subcolección **`payment_splits`** (no array en el padre en docs nuevos). Retorna `RegisterPurchaseResult` para mensaje de precios recalculados.
- **`PurchaseFirestoreService`:** `getPurchases`, **`getPurchaseDetails(purchaseId)`** (subcolección `details`), **`getPurchasePaymentSplits(purchaseId)`**.
- **`PurchaseRepository`:** `getPurchases` → `List<PurchaseModel>`, `getPurchaseDetails` → `List<PurchaseDetailModel>`, **`getPurchasePaymentSplits`** (mapas solo en servicio).
- **UI compras:** flujo de registro con widgets de carrito/resumen (**`AddPurchaseProduct`**, banners de resumen/revisión, **`PurchaseReviewSummaryBar`** → **`DetailSumaryCart`** con **`RoundedDraggableSheetShell`**); **`PurchaseWeightedPreviewSection`** + **`showPurchaseWeightedPreviewProductDialog`**: resumen compacto de productos con cambio de costo, switches por producto para persistir precios de venta, detalle en modal con tabla Actual/Nuevo y etiquetas de tendencia. **UI historial compras:** **`PurchaseHistoryController`** (`selectedRange`, **`loadPurchasesForRange`**, `InventoryBinding`), **`PurchaseHistoryPage`** + **`PeriodSelector`** en **`SummaryBanner`**, tarjetas **`PurchaseCard`**, **`PurchaseDetailSheet`** (mismo patrón visual que detalle de venta); entrada desde **`PurchasePage`** (AppBar historial).

### Finanzas

- **`FinancialFirestoreService`:** `watchActiveAccounts` (mapas), `createAccount`, `deactivateAccount`, **`creditAccountBalance`** (transacción única: `increment` en cuenta + `set` en `account_balance_credits`), **`transferBalance`** (transacción única: `increment` en cuentas + `set` en `balance_transfers`), **`getAccountBalanceCredits`** / **`getBalanceTransfers`** (queries `user_id` + `orderBy created_at desc`, límite configurable).
- **`FinancialRepository`:** **`creditAccountBalance`**, **`getAccountBalanceCredits`** → **`AccountBalanceCreditRecord`**; **`transferBalance`**, **`getBalanceTransfers`** → **`BalanceTransferRecord`**; modelos **`CreditAccountBalanceParams`**, **`AccountBalanceCreditRecord`**, **`TransferBalanceParams`**, **`BalanceTransferRecord`** (`fromMap` / `fromFirestore`).
- **`FinancialAccountsController`** en **`lib/modules/financial/`** (`totalBalanceAcrossAccounts`), UI **`FinancialAccountsSection`** (chips **Recargar cuenta** → **`Routes.ACCOUNT_BALANCE_CREDIT`**, **Transferir saldo** → **`Routes.BALANCE_TRANSFER`**, **Historial** de transferencias → **`Routes.BALANCE_TRANSFER_HISTORY`**), diálogos **`CreateAccountDialog`** / **`DeleteAccountDialog`**, **`AccountChip`**. Módulos **`lib/modules/account_balance_credit/`** e **`lib/modules/balance_transfer/`** — formularios e historial; **`InventoryBinding.clearUserSessionDependencies`** incluye controladores de ingreso, transferencia e historiales asociados.

#### Verificación — transferencias de saldo (MVP cerrado; reglas en `docs/firestore_rules_balance_transfers.md`)

| Ítem roadmap | Estado | Notas |
|--------------|--------|--------|
| §1 Alcance (cuentas distintas/activas, COP, registro + `performed_by_name`, `note`) | Cumplido | Validado en **`FinancialFirestoreService.transferBalance`**; snapshots `from_account_name` / `to_account_name` en el doc. |
| §2 Arquitectura Controller → Repository → Service | Cumplido | Sin Firestore en controladores; **`BalanceTransferController`** → **`FinancialRepository`** → **`FinancialFirestoreService`**. |
| §2 Modelos `TransferBalanceParams`, `BalanceTransferRecord` | Cumplido | En **`lib/data/models/`**, export en **`models.dart`**. |
| §3 Transacción única (lecturas, validaciones, updates, `set`) | Cumplido | Un solo **`runTransaction`** en **`transferBalance`**. |
| §4 Módulo `balance_transfer/` (pages, widgets, controllers, barrel) | Cumplido | **`transfer_card.dart`** extraído; bindings según **`docs/ARCHITECTURE.md`** viven en **`lib/core/bindings.dart`** (no duplicados en el módulo). |
| §4 Rutas + middleware | Cumplido | **`app_pages.dart`**, **`AuthMiddleware`**, **`Routes.BALANCE_TRANSFER`** / **`BALANCE_TRANSFER_HISTORY`**. |
| §4 Entrada UX panel cuentas | Cumplido | **`FinancialAccountsSection`** (chips horizontales con scroll). |
| §5 Validaciones (monto, ids, nombre trim, ≤120, saldo, ownership) | Cumplido | Servicio + validación UX en controlador; **`kBalanceTransferPerformedByNameMaxLength`**. |
| §6 Orden implementación pasos 1–5, 7–8 | Cumplido | Pasos 1–5 y 7 (doc reglas) + 8 (historial) en código. |
| §6–9 Pruebas manuales + tests en repo | Cumplido | QA manual (paso 6 del roadmap). **Automatizado:** `test/balance_transfer_record_test.dart`, `test/widget_test.dart` (`TransferCard`), `test/financial_transfer_balance_fake_firestore_test.dart` (`fake_cloud_firestore`); `flutter test`. |
| §7 Reglas Firestore | Cumplido | Reglas para `balance_transfers` **desplegadas** en Firebase; referencia y fragmento en **`docs/firestore_rules_balance_transfers.md`**. |
| §7 Índice compuesto query historial | Cumplido | Índice creado en consola Firebase cuando la query lo exigió (o equivalente según despliegue). |
| §7 DoD (`.toCOP`, sin Firebase en controllers, `PROJECT_CONTEXT`) | Cumplido | Montos con **`.toCOP`** en UI; errores vía **`FailureMapper`** / **`CustomSnackbar`**. |

**Alineación `.cursor/rules`:** **`flutter-architecture.mdc`** — capas, `///` en servicio/repo/controladores tocados, `.toCOP`, `fromMap`/`fromFirestore`. **`ui-custom-widgets-reuse.mdc`** (módulo transferencias) — **`CustomTextField`**, **`CustomMultilineTextField`**, **`PrimaryButton`**, **`CustomDropdownHideUnderline`** en **`BalanceTransferPage`**; fechas en historial vía **`formatShortDateTime`** en **`TransferCard`** (`core/utils/date_format_utils.dart`).

### Deudas / fiados (implementado — MVP+)

**Documentación detallada del módulo (flujos, pantallas, rutas, widgets core):** [`docs/MODULE_DEBTS.md`](docs/MODULE_DEBTS.md).

**Roadmap (pendiente de implementación):** cuenta única por deudor, reapertura si estaba pagada y líneas acumulativas — [`docs/ROADMAP_DEBTS_REOPEN_AND_APPEND.md`](docs/ROADMAP_DEBTS_REOPEN_AND_APPEND.md).

- **Firestore:** colecciones `debtors`, `debts`; subcolecciones `lines` y `payments` bajo cada deuda (`firebase_service.dart`: `collectionNameDebtors`, `collectionNameDebts`, `collectionNameDebtLines`, `collectionNameDebtPayments`).
- **Servicio:** `DebtFirestoreService` — `createDebtor`, `updateDebtor` (sincroniza `debtor_name` en fiados del deudor), `watchDebtors`, `watchDebts`, `getDebtorMap`, `getOpenDebtMapsForDebtor`, `createDebt`, `appendLinesToOpenDebt` (servicio; sin UI de ampliación desde detalle), `registerDebtPayment` (abono + cuenta + cierre + venta ledger si saldo 0), lecturas de cabecera/líneas/pagos.
- **Repositorio:** `DebtRepository`; **controllers:** `DebtsController`, `CreateDebtController`, `DebtDetailController` (sin Firebase directo).
- **UI — flujo por deudor:** **`DebtsPage`** lista **deudores con saldo** (agrupado `DebtorDebtGroup`), búsqueda, **saldo total pendiente** global; menú **Editar deudor** en tarjeta; tap → **`DebtorDebtsPage`** (`Routes.DEBTOR_DEBTS`) con chips **Con saldo / Pagados / Todos** (`Rx` + `Obx`), saldo pendiente del deudor, **editar deudor** en AppBar y lista de fiados; tap → **`DebtDetailPage`**. **`DebtorFormDialog`** (`debtor_form_dialog.dart`): modal único crear/editar deudor (nombre + teléfono, `updateDebtor` / `createDebtor`). **`CreateDebtPage`**: alta de líneas con **`AddDebtLineSheet`** (temperatura si dual → tarjetas `sale_presentations` → cantidad y precio pactado); solo productos configurables.
- **Export PDF estado de cuenta (fiados abiertos):** botón en **`DebtorDebtsPage`** → **`DebtRepository.buildOpenDebtorStatement`** + **`DebtorStatementPdfBuilder`**; móvil comparte vía **`SharePlus`** (`share_plus`); **web** descarga automática (`platform/pdf/debtor_statement_pdf_delivery_web.dart`, `package:web`). Tests: `test/debtor_statement_pdf_test.dart`. Detalle: [`docs/MODULE_DEBTS.md`](docs/MODULE_DEBTS.md).
- **Abono:** **`RegisterDebtPaymentSheet`** — pie **Pagar total** | **Registrar**; **`PaymentMethodAccountSelector`**.
- **Pagar todo (deudor):** botón en **`DebtorDebtsPage`** → **`RegisterDebtorFullPaymentSheet`**; liquida todos los fiados abiertos visibles con una cuenta; modal de carga (`CustomLoadingDialog`) al confirmar.
- **Liquidación:** venta ledger sin segundo descuento de stock; **`SaveSaleParams.saleRecordedAt`** con fecha de **creación del fiado** para el campo `sales.date` cuando liquida (histórico alineado al día del fiado); **`SaveSaleParams.totalCostCop`** desde **`debts.total_cost_cop`** (CMV congelado al crear/ampliar el fiado).
- **Cabecera fiado:** `debts.total_cost_cop` se incrementa en `createDebt` y `appendLinesToOpenDebt` (`sale_cost_utils.dart`).
- **Confirmación anti-error (alta):** modal previo a `createDebt` con impacto en stock.
- **Tests:** `test/debt_flow_fake_firestore_test.dart`, `test/debtor_update_fake_firestore_test.dart`.
- **Pendiente típico:** reglas/índices Firestore en consola si faltan; evolutivos (anulación de fiado, etc.) en backlog.

### Resumen «Semana a semana» (`week_summary/`)

- **Doc de módulo:** [`docs/MODULE_WEEK_SUMMARY.md`](docs/MODULE_WEEK_SUMMARY.md) (UI, rutas, Firestore, capas, tests, limitaciones).
- **Entrada:** **Inventario** → **Semana a semana** (`Routes.WEEK_SUMMARY`); historial de disposiciones (`Routes.OWNER_PROFIT_DISPOSITION_HISTORY`) desde la misma pantalla.
- **Datos:** composición en **`WeekSummaryComposer`** + **`week_summary_math`**; CMV desde `sales.total_cost_cop` (histórico) con fallback legacy por detalle; persistencia disposiciones en **`FinancialFirestoreService`** / **`FinancialRepository`** (colecciones `owner_profit_*`). Sin Firebase en controllers.
- **Tests:** `test/week_summary_math_and_composer_test.dart`, `test/owner_profit_disposition_fake_firestore_test.dart`.

### Extractos trimestrales (`quarter_extracts/`)

- **Doc de módulo:** [`docs/MODULE_QUARTER_EXTRACTS.md`](docs/MODULE_QUARTER_EXTRACTS.md).
- **Entrada:** **Inventario** → **Otras acciones** → **Extractos** (`Routes.QUARTER_EXTRACTS`).
- **Flujo:** hub con **Extracto de ventas** / **Extracto de compras** → selector trimestre calendario (sheet o diálogo según ancho) → `CustomLoadingDialog` → PDF vía **`deliverPdfBytes`**.
- **Capas:** `QuarterExtractsController` → repos de extracto (inyectados en binding con `fenix: true`) → repos de ventas/compras.
- **Ventas:** total vendido y detalle por transacción (fecha, descripción, ítems, total); sin líneas de producto ni costos.
- **Compras:** total comprado y detalle por transacción (fecha, proveedor, productos vía `description`, ítems, total); sin subcolección `details`.
- **Tests:** `test/quarter_period_range_utils_test.dart`, `test/sales_quarter_extract_math_test.dart`, `test/purchase_quarter_extract_math_test.dart`, `test/sales_quarter_extract_pdf_test.dart`, `test/purchase_quarter_extract_pdf_test.dart`.

### Cierre de caja (`cash_shift/`)

- **Doc de módulo:** [`docs/MODULE_CASH_SHIFT.md`](docs/MODULE_CASH_SHIFT.md) — modelo mayor/menor/banco, wizard, Reporte Z, reglas de calendario, enrutamiento, organización `actions/` + `widgets/` y checklist de cierre.
- **Entrada:** **Inventario** → **Cierre de caja** (`Routes.CASH_SHIFT`); banner recordatorio; gate turno vencido en home.
- **Capas:** **`CashShiftController`** → **`CashShiftRepository`** → **`CashShiftFirestoreService`** + **`CashShiftLedgerService`** + **`CashShiftReportComposer`**; sesión en **`cash_shift_session.dart`**; orquestación UI en **`actions/`**.
- **Web:** `CustomScaffold` con AppBar «Volver»; `openShift` ejecuta queries de calendario fuera de `runTransaction` (limitación Firestore web).
- **Validación efectivo negativo (fix jul 2026):** en `closeShift` la comprobación «El efectivo contado no puede ser negativo» solo aplica a las cuentas arqueadas físicamente (`arqueoAccountIds`). Las cuentas espejadas del ledger (p. ej. banco) guardan el **esperado**, que puede ser negativo (más egresos que saldo), por lo que no se rechazan aunque el efectivo contado sea positivo.
- **Tests:** `test/cash_shift_fake_firestore_test.dart`, `test/cash_shift_calendar_rules_test.dart`, `test/cash_shift_account_routing_test.dart`, `test/cash_shift_report_pdf_test.dart`, `test/cash_close_reminder_test.dart`, `test/cash_shift_closed_mobile_widget_test.dart` y utilidades asociadas.
- **Firestore:** reglas e índices en [`docs/firestore_rules_cash_shifts.md`](docs/firestore_rules_cash_shifts.md) — **desplegar** en consola por entorno.

### Proveedores (pagos) y gastos operativos (`operational_expenses/`)

- **Firestore proveedores:** colección **`suppliers`** — ficha `name`, `phone`, `email`, `user_id`, **`outstanding_debt_cop`** (total reconocido por pagar; ≥ 0), timestamps. Subcolección **`balance_movements`**: **`movement_type` `payment`** o **`new_debt`**; monto, **nota obligatoria**, `movement_date`; cuenta solo en **`payment`** (`financial_account_id` / `financial_account_name`; vacíos en **`new_debt`**). **`new_debt`** incrementa `outstanding_debt_cop` **sin** tocar cuentas. **`payment`** reduce `outstanding_debt_cop` hasta 0 y **descuenta** `financial_accounts.current_balance` en la misma transacción. Mismo prefijo **`pruebas_`** en flavor **developer**.
- **Firestore gastos:** colección **`operational_expenses`** (`collectionNameOperationalExpenses`); alta atómica con débito en **`financial_accounts`**. Listado por `user_id`, `status == active` y rango de `expense_date` (filtros Día/Semana/Mes: `PeriodFilter` + `supplier_period_range_utils.dart`). Query compuesta puede requerir **índice** en consola (`user_id`, `status`, `expense_date`).
- **Capas:** `SuppliersController`, `CreateSupplierController`, `SupplierDetailController`, **`OperationalExpensesListController`**, **`RegisterOperationalExpenseController`** → **`OperationalExpenseRepository`** → **`OperationalExpenseFirestoreService`** (sin Firebase en controllers).
- **UI / rutas proveedores:** `SuppliersPage`, `CreateSupplierPage`, `SupplierDetailPage`; bindings **`SuppliersBinding`**, **`CreateSupplierBinding`**, **`SupplierDetailBinding`** (`_ensureSupplierDependencies`; detalle y movimientos también **`_ensureFinancialDependenciesForBalanceTransfer`**). Rutas **`Routes.SUPPLIERS`**, **`SUPPLIER_CREATE`**, **`SUPPLIER_DETAIL`**. **Gastos:** **`OperationalExpensesPage`** + **`openRegisterOperationalExpenseSheet`**; **`OperationalExpensesBinding`**, **`RegisterOperationalExpenseBinding`**; **`Routes.OPERATIONAL_EXPENSES`**. Entrada desde **Inventario** (`InventoryQuickActionsSection`). **Alta proveedor:** confirmación previa (`CustomAlertDialog`) antes de persistir. **Detalle proveedor:** hero (**por pagar** + **pagos del periodo**), chips Día/Semana/Mes, historial unificado de **pagos y deudas**, CTA **«Agregar deuda»** / **«Registrar pago»** y hoja **`RegisterSupplierMovementSheet`** (deuda: monto y nota; pago: monto, nota y cuenta). **Tests:** `test/create_supplier_controller_test.dart`, **`test/supplier_payment_debits_account_fake_firestore_test.dart`**, `test/operational_expense_register_fake_firestore_test.dart`.
- **Pendiente evolutivo (gastos):** anulación (`voided`), edición con compensación (BR-G07); reporting agregado utilidad neta — ver [`docs/ROADMAP_OPERATIONAL_EXPENSES.md`](docs/ROADMAP_OPERATIONAL_EXPENSES.md).

### Home (contenedor de app)

- **`HomeController`** + **`HomePage`**: conmutación de índice entre pantallas; **`HomeNavigationRail`**, **`HomeBottomNavigationBar`**, **`HomeNavDestinations`**. Sin lógica de cuentas (movida al módulo **`financial`**).

### Documentación en código

- Política de comentarios `///` y foco en stock/transacciones: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).
- **Módulo «Semana a semana»:** referencia única [`docs/MODULE_WEEK_SUMMARY.md`](docs/MODULE_WEEK_SUMMARY.md).

---

## ❌ Pendiente o incompleto (gaps principales)

- Sugerencia de precio por **margen objetivo** (UI) y uso de costo en reportes agregados.
- Índice Firestore si la query por día (`sales` / `purchases`) falla en consola.
- **Conciliación / dashboard financiero ampliado** (totales del día desde `sales`/`purchases`) — plan por fases en [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md).
- **Evolutivo fiados:** anulación de deuda abierta con política de stock, reglas/índices en Firebase si faltan en un entorno.
- **Anulación de ventas** con reversión de stock (y reverso de saldo en cuenta cuando aplique).
- **Reportes de utilidad neta**; descuento en métricas de ingresos.
- Exportaciones PDF/CSV en otros módulos (ventas, inventario agregado); ampliar cobertura de tests más allá de promedio ponderado, compra, fiados PDF y **transferencias de saldo** (servicios/flows restantes).
- **Roles:** desplegar reglas Firestore de [`docs/firestore_rules_roles.md`](docs/firestore_rules_roles.md) en consola Firebase (enforcement backend).
- Informes agregados que distingan ventas con `payment_mode` / múltiples filas por `payment_splits`.
- **Post–promedio ponderado:** pendiente flag por producto «precios bloqueados» y umbral COP configurable en UI (hoy 500 fijo en `kWeightedAverageMinCostPerBoxDeltaCopForRetailPrices`).

---

## 🗺️ Roadmap por horizonte

### Fase 1 — Operación y finanzas base (corto plazo)

- Auth y errores: **hecho** base.
- Costos y precios en producto: **costo por caja + márgenes en formulario hecho**; reporting agregado pendiente.
- Caja/cuentas: catálogo + UI + transferencia en baja **hecho**; **transferencia entre cuentas activas** (`balance_transfers`) **hecho**; movimiento de saldo con venta/compra **hecho**.
- Fiados/deudas: **MVP hecho** (crear deuda con descuento de stock, abonos a cuenta, cierre y venta ledger); reglas en nube y UX fina según entorno.
- Descuento por venta: **hecho**; en reportes: **pendiente**.
- Inventario: desglose caja/sixpack/unidad y alerta visual de reabastecer **hecho**.
- **Productos configurables (Fase 1):** flujo **principal** en alta/edición/venta/compra/fiado (`sale_presentations`, sheets unificados). Handoff: [`docs/modulo_productos/ESTADO_Y_PENDIENTES.md`](docs/modulo_productos/ESTADO_Y_PENDIENTES.md). Legacy `ProductFormPage` solo sin `pricing_mode`.

### Fase 2 — Expansiones (mediano plazo)

- Anulación de ventas (stock + auditoría; saldo cuando aplique).
- Reportes de utilidad neta.
- **Reportes / dashboard operativo** (vendido, comprado, periodos): seguir [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md).

### Fase 3 — Escala (largo plazo)

- Dashboard ejecutivo, exportaciones, roles (continuación del roadmap de reportes en [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md)).

---

## 🛠️ Plan técnico destacado (por archivo)

| Área | Archivos / notas |
|------|------------------|
| Producto / stock UI | `product_model.dart` — `costPerBoxCOP`, umbrales, desglose 24/6/unidad, `needsRestock`, márgenes `grossMarginCOP`. Configurable: `ConfigurableProductMapper`, `modules/inventory/products/`, rutas `CONFIGURE_PRODUCT*`. |
| Grid inventario | `inventoty_page.dart` — `CardInventoryProduct`, `product_form_page_detail.dart`, `build_stock_breakdown_table.dart`, `build_margin_matrix.dart`, `StackFit.expand`, `LayoutBuilder` + `crossAxisCount`. |
| Venta + saldo | `sales_firestore_service.dart` — `saveSale(SaveSaleParams)`, transacción stock + cuenta + doc + subcolección **`payment_splits`** + `details`; líneas configurables con `sale_presentation_id`. `sales_controller.dart` — carrito configurable (`cart_line_quantity_utils`, cantidades en resumen), **`resetProductSearch()`** al agregar línea desde buscador/escáner/sheet. UI inline: **`sales_page.dart`**, **`sales_product_lookup_field.dart`**, **`sales_product_search_dropfield.dart`**, **`sales_cart_section.dart`**, **`sales_checkout_section.dart`**, **`sales_confirm_bar.dart`**, animaciones en **`sales_cart_item_entrance.dart`**. Resumen sheet: **`sales_summary.dart`**, **`build_cart_item.dart`**, **`sale_business_date_row.dart`**. Barcode por presentación: **`presentation_barcode_lookup.dart`**, **`sale_product_lookup_options.dart`**, **`BarcodeScannerSheet`**. Historial filtros: **`sales_history_report_filters.dart`**. |
| Compra + saldo | `purchase_firestore_service.dart` — `registerPurchase` (promedio ponderado costo/precios), `getPurchases`, `getPurchaseDetails`; validación de saldo. `weighted_average_pricing.dart`, `purchase_weighted_preview.dart`, `register_purchase_params.dart` (`RegisterPurchaseResult`), `StockMovementService.aggregatePurchaseLineTotalsByProduct`. |
| Vista previa compra | `purchase_weighted_preview_section.dart` — `PurchaseWeightedPreviewSection`, `showPurchaseWeightedPreviewProductDialog`; `PurchaseController.computeWeightedPurchasePreview`. |
| Modelos compra | `purchase_models.dart` (`PurchaseModel`), `purchase_detail_model.dart` (`PurchaseDetailModel`). |
| Historial compras UI | `purchase_history_page.dart`, `purchase_history_controller.dart`, `purchase_card.dart`, `purchase_detail_sheet.dart` (`RoundedDraggableSheetShell`, `DetailPaymentSplitsList`, `DocumentLineDetailCard`, `PurchaseDetailModel.historyDetailMetaLine`). |
| Selector pago + cuenta | `payment_method_account_selector.dart` (core), usa `FinancialAccountsController`. |
| Shell app / navegación | `home_page.dart`, `home_controller.dart`, `home_navigation_rail.dart`, `home_bottom_navigation_bar.dart`, `home_nav_destinations.dart`. |
| Módulo finanzas (UI) | `modules/financial/` — `financial_accounts_controller.dart`, `financial_accounts_section.dart`, diálogos, `account_chip.dart`. **`modules/account_balance_credit/`** — `account_balance_credit_page.dart`, `account_balance_credit_history_page.dart`, `account_balance_credit_card.dart`, controladores. **`modules/balance_transfer/`** — `balance_transfer_page.dart`, `balance_transfer_history_page.dart`, `transfer_card.dart`, controladores. Bindings en **`core/bindings.dart`** (ingreso y transferencias + historiales). |
| Selector fecha (históricos) | `calendar_day_filter_picker.dart` — `pickCalendarDayForFilter`. |
| DTOs persistencia | `save_sale_params.dart` (incl. `saleRecordedAt` para fecha de venta), `register_purchase_params.dart`. |
| Historial ventas (modelo + UI + query) | `sales_models.dart` (`SaleModel`, `paymentSplits`, `defersPaymentSplitDetail`), `sale_detail_model.dart` (`historyDetailMetaLine`, presentación/temperatura), `history_sale_card.dart`, `detail_sale_modal.dart` (`RoundedDraggableSheetShell`, `DetailPaymentSplitsList`, `DocumentLineDetailCard`), `HistoryController` (`loadDetails`, `paymentSplits`, `clearDetails`), `SalesRepository.getSales` / **`getSalePaymentSplits`**, `sales_firestore_service` (`getSales`, **`getSalePaymentSplits`**). |
| Finanzas | `financial_firestore_service.dart` (`creditAccountBalance`, `getAccountBalanceCredits`, `transferBalance`, `getBalanceTransfers`, streams), `financial_repository.dart`, `credit_account_balance_params.dart`, `account_balance_credit_record.dart`, `transfer_balance_params.dart`, `balance_transfer_record.dart`, `modules/financial/*`, `modules/account_balance_credit/*`, `modules/balance_transfer/*`, `app_pages` (rutas transferencias e ingreso de saldo). |
| Deudas / fiados | [`docs/MODULE_DEBTS.md`](docs/MODULE_DEBTS.md); `debt_firestore_service.dart`, `debt_repository.dart`, `debtor_form_dialog.dart`, export PDF (`DebtorStatementPdfBuilder`), `modules/debts/*`, rutas `DEBT_CREATE` / `DEBT_DETAIL` / **`DEBTOR_DEBTS`**, tests `debt_flow`, `debtor_update`, `debtor_statement_pdf`. |
| Proveedores y gastos | `operational_expense_firestore_service.dart`, `operational_expense_repository.dart`, modelos `supplier_*`, `operational_expense_*`, `register_operational_expense_params.dart`, `modules/operational_expenses/*`, rutas `SUPPLIERS` / `SUPPLIER_*` / `OPERATIONAL_EXPENSES`, `register_operational_expense_sheet.dart` (`openRegisterOperationalExpenseSheet`), `firebase_service.dart` (`collectionNameSuppliers`, `collectionNameSupplierBalanceMovements`, `collectionNameOperationalExpenses`), `financial_account_transaction_helpers.dart` (débito cuenta pago proveedor y gasto), `inventory_page.dart` + `inventory_quick_actions_section.dart`, tests `operational_expense_register_fake_firestore_test.dart`, **`supplier_payment_debits_account_fake_firestore_test.dart`**, `create_supplier_controller_test.dart`. |
| Semana a semana | [`docs/MODULE_WEEK_SUMMARY.md`](docs/MODULE_WEEK_SUMMARY.md); `modules/week_summary/*`; `data/repositories/week_summary/week_summary_repository.dart`; `data/services/week_summary/week_summary_composer.dart`, `week_summary_math.dart`; `financial_repository.dart` + `financial_firestore_service.dart` (retiros/reinversiones); rutas `WEEK_SUMMARY`, `OWNER_PROFIT_DISPOSITION_HISTORY`; tests `week_summary_math_and_composer_test.dart`, `owner_profit_disposition_fake_firestore_test.dart`; reglas [`docs/firestore_rules_owner_profit_disposition.md`](docs/firestore_rules_owner_profit_disposition.md). |
| Extractos trimestrales | [`docs/MODULE_QUARTER_EXTRACTS.md`](docs/MODULE_QUARTER_EXTRACTS.md); `modules/quarter_extracts/*`; `sales_quarter_extract_repository.dart`, `purchase_quarter_extract_repository.dart`; `quarter_period_range_utils.dart`; PDF builders + file names; ruta `QUARTER_EXTRACTS`; tests `quarter_period_range_utils_test.dart`, `sales_quarter_extract_*`, `purchase_quarter_extract_*`. |
| Confirmación de deuda (UI) | `modules/debts/widgets/create_debt_summary_bar.dart`, `modules/debts/widgets/create_debt_confirmation_dialog_content.dart`, `core/widgets/dialogs/custom_alert_dialog.dart`, `core/services/stock_movement_service.dart` (`buildStockPreview`), `data/models/product_stock_preview.dart`. |
| Auth rutas | `auth_middleware.dart`, `auth_repository.dart`. |
| Reportes / dashboard (futuro) | Roadmap por fases: [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md) — queries por rango, agregados, módulo UI. |

**DoD módulo financiero (objetivo):** venta/compra no confirman sin actualización coherente de saldo; historial de docs con cuenta; panel refleja saldos alineados con operaciones reales; **transferencias entre cuentas activas** con registro en `balance_transfers` y transacción única. **Estado:** cumplido en escritura transaccional (incl. transferencias), **QA manual** del flujo de transferencias e **historial**, y **reglas Firestore** para `balance_transfers` desplegadas en Firebase (ver [`docs/firestore_rules_balance_transfers.md`](docs/firestore_rules_balance_transfers.md)); pendiente reporting agregado.

---

## 📋 Backlog accionable (tareas abiertas)

Marcar en este mismo documento al completar (`[x]` / `[ ]`).

### Prioridad alta

- [x] Campos y UI de costo/margen en producto: **`costPerBoxCOP`**, **`targetMarginPercentAmbient`** / **`targetMarginPercentCold`**, sugerencias en **`BuildPriceMatrix`** (`costo / (1 − %/100)`, margen sobre precio). Tabla **`BuildMarginMatrix`**. Pendiente: reportes agregados.
- [x] Integrar `current_balance` en la escritura de venta (transacción unificada).
- [x] Integrar `current_balance` en la escritura de compra (transacción unificada).
- [x] Módulo deudas/fiados (modelos, servicio, repositorio, UI desde Inventario; cierre con venta ledger). *Opcional futuro:* atajo desde flujo de venta en caja.
- [x] Transferencias de saldo entre cuentas activas (`balance_transfers`, UI Inventario, reglas documentadas en `docs/firestore_rules_balance_transfers.md`).
- [x] Ingreso de saldo externo con nota obligatoria (`account_balance_credits`, UI Inventario «Recargar cuenta», historial; fragmento de reglas en `docs/firestore_rules_account_balance_credits.md` — desplegar en Firebase).
- [x] **Proveedores (pagos con débito en cuenta)** y **gastos operativos** (Fase 1: listado, alta, filtros periodo): módulo `operational_expenses/`, tests Firestore indicados en la sección del mismo nombre.
- [ ] Estandarizar try/catch + `FailureMapper` en todos los servicios que falten; mensajes UI uniformes.
- [x] **Productos configurables — flujo principal de alta** (`openConfigureProductPage` desde Inventario y FAB Productos).
- [x] **Productos configurables — venta** (`sale_presentations`, carrito/resumen, tests utils).
- [x] **Productos configurables — compra** (sheet `sale_presentations`, UI `PurchasePage`, detalle Firestore).
- [x] **Productos configurables — fiado** (`AddDebtLineSheet`, Firestore `sale_presentation`).
- [ ] **Productos configurables — test E2E** `saveSale` con línea configurable (`fake_cloud_firestore`).
- [x] **Productos configurables — edición estable** (binding alta, dropdown costo ml/g, `stock_quantity` + hydrate calculadora).
- [x] **Productos configurables — historial compra UI** (`PurchaseDetailModel` + detalle con `presentation_name` / `sale_presentation`).
- [x] **Productos configurables — vista previa compra** costo/precios al confirmar por `sale_presentations` (no solo mapa `prices` legacy).
- [x] **Historial ventas — filtro por categoría** (chips + «Ver más» sheet; `category_id` en detalle de venta).
- [x] **Cierre de caja diario (POS Fase 2):** `cash_shifts`, caja mayor/menor, conciliación banco, wizard arqueo, reglas de calendario, Reporte Z, `shift_id`, bloqueo ventas/compras, recordatorio — [`docs/MODULE_CASH_SHIFT.md`](docs/MODULE_CASH_SHIFT.md), GUIA §3.3.4, reglas `docs/firestore_rules_cash_shifts.md`.

### Prioridad media

- [ ] Anulación de ventas (`cancelSale`, stock, auditoría + saldo).
- [ ] Reportes utilidad neta y uso de descuento en métricas.
- [ ] Validación estricta cuenta tipo caja vs banco según método de pago.
- [ ] Agregados del día / conciliación desde `sales` y `purchases` — guía: [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md).
- [x] Pantalla historial de compras (`PurchaseHistoryPage` + controller + detalle en bottom sheet); crear índice Firestore si la query por **rango de fechas** (`user_id` + `date` + `orderBy`) lo exige.

### Prioridad baja

- [x] **Roles dueño/ayudante (MVP app):** `users/{uid}.role`, middleware, UI y alta ayudante por dueño — ver [`docs/ROLES_AND_PERMISSIONS.md`](docs/ROLES_AND_PERMISSIONS.md).
- [ ] Dashboard ejecutivo, export PDF/CSV (fases 4–5 en [`docs/ROADMAP_REPORTS_DASHBOARD.md`](docs/ROADMAP_REPORTS_DASHBOARD.md)).
- [ ] Ampliar tests (stock/moneda, más casos de compra, otros servicios); revisión de índices Firestore para históricos. *Base:* `weighted_average_pricing_test.dart`, `purchase_weighted_preview_test.dart`, **`balance_transfer_record_test.dart`**, **`financial_transfer_balance_fake_firestore_test.dart`**, **`account_balance_credit_fake_firestore_test.dart`**, **`widget_test.dart`** (transferencias).
- [ ] `toFirestore` en `FinancialAccountModel` si se edita cuenta desde cliente sin servicio dedicado.
- [x] Historial en UI de transferencias (`balance_transfers` por fecha, ruta `Routes.BALANCE_TRANSFER_HISTORY`, acceso desde panel de cuentas y pantalla de transferencia); índice compuesto si la query lo exige.
- [x] Historial de ingresos de saldo (`account_balance_credits`, `Routes.ACCOUNT_BALANCE_CREDIT_HISTORY`, acceso desde barra de la pantalla «Recargar cuenta»).
- [ ] Ledger unificado `financial_movements` opcional si se consolidan más tipos de movimiento (hoy `balance_transfers` + `account_balance_credits` cubren transferencias e ingresos externos).

### Ya cubierto (no reabrir como tarea nueva)

Auth base, `AppFailure`/`FailureMapper`, Logger, StockMovement, descuento venta, catálogo cuentas con total y baja+transferencia, trazabilidad pago en venta/compra (códigos + etiquetas), `CustomDropdownHideUnderline`, `LayoutService` (centrado inventario + métricas panel cuentas), **`PaymentMethodAccountSelector`**, **`SaveSaleParams` / `RegisterPurchaseParams`**, **`PurchaseModel` / `PurchaseDetailModel`** (incl. `historyDetailMetaLine`), **`getPurchases` / `getPurchaseDetails`**, historial compras/ventas con **`PeriodSelector`** (día/semana/mes; total del periodo), modales de detalle con **`RoundedDraggableSheetShell`** y líneas en **`DocumentLineDetailCard`**, modal de tramo con **total/restante sugerido**, **`flutter_localizations` + `initializeDateFormatting('es')` en `main`**, **`SaleModel`** con descuento y cuenta, **`SalesController`** sin exigir suma de pagos = total, **inventario: `CardInventoryProduct` + `product_form_page_detail` + desglose por presentación + badge reabastecer + grid uniforme**, **módulo `financial/`** separado de **`home/`**, **shell `HomePage` con rail / bottom bar responsivo**, widgets de **historial ventas** (`HistorySaleCard`, lista, banner de periodo) y **compras** (tarjetas, carrito/resumen en flujo de registro, layout scroll seguro en `SalesSummary` / `DetailSumaryCart`), **promedio ponderado al comprar** (`weighted_average_pricing`, transacción compra, vista previa + modal, tests unitarios base), **`FinancialFirestoreService.watchActiveAccounts` → mapas**, **módulo `debts/`** (listado/alta/detalle, abonos, `recordSaleLedgerOnly`, helpers transaccionales de cuenta/venta en `docs/ARCHITECTURE.md`), documentación `///` en capas tocadas.

---

## 🧭 Criterios técnicos vigentes

Ver **[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)** (única fuente de verdad para criterios técnicos y de carpetas). Incluye checklist de **cierre de módulo** y flujo de **publicación APK/web** vía [`scripts/release_apk_and_web.sh`](scripts/release_apk_and_web.sh). Flavors Android/iOS y Firebase: **[`docs/FIREBASE_AND_FLAVORS.md`](docs/FIREBASE_AND_FLAVORS.md)**.

---

## 🎯 Objetivo operativo

App estable, trazable y auditable para el día a día: inventario consistente (unidades y vista por caja/sixpack/unidad), ventas y compras seguras con saldos alineados, visibilidad financiera en panel de cuentas y datos listos para reportes futuros.
