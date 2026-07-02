# Módulo ventas — pantalla inline, búsqueda y barcode

**Última actualización:** julio 2026.

Documentación del rediseño de **`SalesPage`**: flujo sin grilla de productos, búsqueda con dropfield, código de barras y animaciones de carrito.

## Flujo de usuario

1. En **Registrar venta**, el usuario escribe en el buscador o escanea (móvil).
2. Al elegir un producto (tap en fila o botón **+**), el buscador **se vacía** y se abre **`AddSaleLineSheet`** (temperatura → presentación → cantidad), o se agrega al carrito si aplica quick-add.
3. Las líneas aparecen en **`SalesCartSection`**; pagos, descuento y fecha en **`SalesCheckoutSection`** (scroll).
4. Pie fijo: **`SalesConfirmBar`** con total a cobrar, **Vaciar** y **Confirmar venta**.

## Widgets principales

| Widget | Ruta | Rol |
|--------|------|-----|
| `SalesProductLookupField` | `sales_product_lookup_field.dart` | Row buscador + escáner; mensaje «Sin coincidencias» |
| `SalesProductSearchDropfield` | `sales_product_search_dropfield.dart` | Wrapper de `SearchAutocompleteDropfield` para productos (máx. 8 ítems) |
| `SearchAutocompleteDropfield` | `core/widgets/inputs/search_autocomplete_dropfield.dart` | Campo + overlay `RawAutocomplete` reutilizable (ventas, fiados, compras) |
| `QuantityStepper` | `core/widgets/inputs/quantity_stepper.dart` | Selector [−] cantidad [+] en carrito, fiados y compras |
| `SalesCartSection` | `sales_cart_section.dart` | `SliverList` de `BuildCartItem` |
| `SalesCheckoutSection` | `sales_checkout_section.dart` | Pagos, descuento, fecha de negocio |
| `SalesConfirmBar` | `sales_confirm_bar.dart` | Pie fijo |
| `SalesEmptyCartPrompt` | `sales_empty_cart_prompt.dart` | Estado vacío + últimos vendidos hoy |
| `SalesShortcutChipsBar` | `sales_shortcut_chips_bar.dart` | Chips horizontales de atajos (top semanal / recientes) |

## Atajos inteligentes (venta rápida)

- **Top semanal:** debajo del buscador, hasta 5 chips con producto + presentación más vendidos en la semana (lun–dom).
- **Recientes hoy:** en carrito vacío, chips con las últimas líneas vendidas en el día.
- **Local-first:** cache en `SharedPreferences`; Firestore (`sales_shortcuts/{userId}/weekly|daily`) solo como respaldo o si no hay datos locales.
- **Actualización:** al confirmar venta se incrementa el ranking y se sincroniza cache local + respaldo remoto en background.
- **Solo presentación configurable:** atajos exigen `sale_presentation_id`; líneas históricas legacy sin presentación se ignoran al leer cache o reconstruir desde historial.
- **Tap en chip:** reutiliza quick-add o `AddSaleLineSheet` según temperatura/presentación del producto.

## Búsqueda (dropfield)

- Patrón visual alineado con **`CustomDropdownHideUnderline`** (deudores): altura 50, radio 12, borde primario al foco.
- Panel desplegable: `Material` elevado, divisores, nombre en negrita, botón circular **+** primario.
- Filtro: **`productsForAutocompleteOptions`** (`foldSpanishSearch`, prioridad por prefijo) vía **`saleProductLookupOptions`** (nombre + código de barras de presentación).
- Solo muestra sugerencias si hay texto; al seleccionar se **reinicia el buscador** y se cierra el overlay (ver *Reinicio del buscador*).
- Web: sin botón escáner; móvil: botón 50×50 junto al campo.
- Mensaje «Sin coincidencias» cuando hay texto y cero opciones (`SalesProductLookupField` + `productSearchQuery`).

### Reinicio del buscador al elegir producto

**Problema resuelto (jun 2026):** tras elegir un producto en el dropfield, el campo podía quedar con el nombre del ítem (comportamiento de `RawAutocomplete.displayStringForOption`) y el usuario no podía buscar el siguiente producto sin limpiar manualmente.

**Comportamiento vigente:**

1. Al tocar una fila o el botón **+** del panel, o al escanear un código, el buscador queda **vacío** de inmediato.
2. El overlay de sugerencias se cierra y el foco sale del campo (`SalesProductSearchDropfield._selectOption`).

**Implementación:**

| Pieza | Rol |
|-------|-----|
| **`SalesController.resetProductSearch()`** | Pone `productSearchQuery` en `''`, `clear()` en `productSearchController` e incrementa `saleSearchFieldEpoch` (post-frame) para recrear el dropfield y limpiar `_selection` interno de `RawAutocomplete`. |
| **`openSaleLineForLookupOption`** | Llama a `resetProductSearch()` al inicio (dropfield y escáner → **`openSaleLineForBarcodeMatch`**). |
| **`openAddSaleLineSheet`** | Llama a `resetProductSearch()` al inicio (hoja de línea y widget legacy **`ListProducts`** si se usa fuera de **`SalesPage`**). |
| **`SalesProductSearchDropfield`** | `displayStringForOption: (_) => ''` para que Flutter **no** vuelque el `displayLabel` al seleccionar; el reset canónico queda en el controller. |

**Estado duplicado (intencional):**

- **Texto visible:** `InventoryController.productSearchController`.
- **Query reactivo (ventas):** `SalesController.productSearchQuery` — usado para «Sin coincidencias» y filtro legacy `filterProductsForSale`.

Ambos se limpian juntos en `resetProductSearch()`. La **X** del campo sigue usando `_clearField` en el dropfield (misma limpieza vía `onQueryChanged('')` + `clear()` del controller compartido).

**No reinicia el buscador:** botón **Vaciar** del carrito (`clearSaleDraft`) — solo carrito, pagos, descuento y fecha; el texto de búsqueda no se toca al vaciar la venta en curso.

## Código de barras y presentaciones

- Campo opcional `barcode` en cada **`SalePresentationModel`** / `sale_presentations[]`; alta en **`AddPresentationSheet`** con **`BarcodeScannerSheet`** (`mobile_scanner`, solo `!kIsWeb`).
- **Escáner (v2.4.1):** overlay **`BarcodeScannerViewfinderOverlay`** — scrim semitransparente, recuadro con esquinas y texto «Centra el código de barras dentro del recuadro». Cierra la hoja antes de invocar `onCodeDetected` (sin flag `_handled` que bloqueara lecturas).
- Ventas: **`findPresentationByBarcode`** → **`SalesController.openSaleLineForBarcodeMatch`** (producto + presentación preseleccionada).
- **Alta rápida al carrito** (`resolveQuickSaleLineAdd` / `resolveQuickSaleLineAddForPresentation`) solo si hay **una** presentación vendible; con varias, se abre **`AddSaleLineSheet`** (presentación del escáner preseleccionada).
- **`AddSaleLineSheet` con presentación preseleccionada (escáner / barcode):** si el producto es dual, al elegir temperatura y la presentación escaneada tiene precio para esa temperatura, confirma la línea sin mostrar el paso de presentación (`_onTemperatureSelected` → `_confirmConfigurable`).
- Búsqueda texto: **`saleProductLookupOptions`** (nombre + coincidencia exacta por código de presentación).

## Animaciones

| Componente | Archivo | Comportamiento |
|------------|---------|----------------|
| Línea de carrito | `sales_cart_item_entrance.dart` | Fade + slide; delay 55 ms × índice (tope 6) |
| Vacío ↔ carrito | `sales_page.dart` + `sales_page_content_transition.dart` | `AnimatedSwitcher` 340 ms |
| Pie confirmar | `sales_confirm_bar_entrance.dart` | Entrada 120 ms después del primer ítem |

Clave estable por línea: **`salesCartLineKey`** (`productId|presentation|temperature`) para no re-animar al incrementar cantidad.

## Historial de ventas (filtros)

- **`CustomFiltersSheet`**: tipo de cuenta (efectivo / banco / mixto) y operador (dueño: todos + ayudantes).
- **`sales_history_report_filters.dart`**: `classifySalePaymentProfile`, `saleMatchesAccountTypeFilter`.
- **`SaleModel`**: `userName`, `parentPaymentSplits` para filtrado sin N+1 en subcolección.

## Tests

- `test/presentation_barcode_lookup_test.dart`
- `test/sale_product_lookup_options_test.dart`
- `test/sales_history_report_filters_test.dart`
- `test/configurable_sale_line_utils_test.dart` — `resolveQuickSaleLineAddForPresentation`, `hasMultipleVendableSalePresentations`
- Suite completa: `flutter test`.

## Referencias

- [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md) — contexto funcional y backlog.
- [`ARCHITECTURE.md`](ARCHITECTURE.md) — capas Controller → Repository → Service.
- [`GUIA_USO_APP.txt`](GUIA_USO_APP.txt) — guía de usuario (secciones 3.5.1, 4 y 10.4–10.6).
- [`docs/ESTADO_HISTORIAL_VENTAS_Y_FILTROS.md`](ESTADO_HISTORIAL_VENTAS_Y_FILTROS.md) — historial y filtros previos.
