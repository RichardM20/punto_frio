# Estado — Rediseño Historial de Ventas y Filtros Reutilizables

**Última actualización:** 26 de mayo de 2026.

---

## Resumen

Rediseño completo de la pantalla de historial de ventas, extracción de widgets de filtro a `core` para reutilización general, centralización de utilidades de formato y búsqueda, y actualización de las reglas de UI del asistente.

---

## ✅ Completado

### 1. Página principal del historial (`lib/modules/sales/pages/history_sales_page.dart`)

- **AppBar azul** (`AppDesignColors.primary`) con título y botón `Icons.tune` que abre el sheet de filtros genérico.
- **Campo de búsqueda** con `SearchProductInput` (usa `CustomTextField` internamente). Filtra transacciones por nombre de producto en la descripción de la venta.
- **Tarjeta de resumen** (`HistorySalesSummaryCard`): total de ventas del periodo y balance consolidado.
- **Listado** (`HistorySalesList`) con pull-to-refresh, estados vacíos extraídos a `HistorySalesEmptyList`.

### 2. Tarjeta de venta rediseñada (`lib/modules/sales/widgets/history_sale_card.dart`)

- Muestra **cantidad + unidad abreviada** (`x3 und`) y nombre del producto usando `parseSaleDescription` / `saleDescriptionQuantityLabel`.
- Múltiples ítems se muestran en una `Column` (una línea por producto).
- Precio total, hora, descuento y advertencia de pago anómalo.

### 3. Filtros genéricos en `core` (`lib/core/widgets/filters/custom/`)

Widgets extraídos de `modules/sales` a `core` para reutilización en cualquier módulo:

| Archivo | Descripción |
|---------|-------------|
| `custom_filters_sheet.dart` | Bottom sheet principal. `StatefulWidget` con estado de borrador (`_pendingRange`, `_pendingCategoryId`). Usa `RoundedDraggableSheetShell`. Recibe callbacks `onSelectedPeriodRange` y `onSelectedCategoryId`; desacoplado de cualquier controller. |
| `history_sales_filters_panel.dart` | `StatelessWidget` presentacional. Recibe `periodRange`, `onPeriodChanged`, `categorySection` como parámetros. |
| `history_sales_filter_category_chips.dart` | Chips de categoría con preview de 5 + "Ver más / Ver menos" vía `LinkTextButton`. |
| `sales_history_category_chip.dart` | Chip visual individual para cada categoría. |
| `history_sales_filter_section_label.dart` | Etiqueta de sección en mayúsculas (`PERIODO`, `CATEGORÍAS`). |
| `history_sales_category_sheet.dart` | Sheet auxiliar para listar todas las categorías. |
| `history_filters.dart` | Barrel file. |

- **`lib/core/widgets/filters/filter.dart`**: barrel que exporta `period_selector.dart` + `custom/history_filters.dart`.

### 4. Utilidades centralizadas en `core`

| Archivo | Qué contiene |
|---------|--------------|
| `lib/core/utils/formatters/date_format_utils.dart` | Listas de meses en español, funciones `monthAbbrEs`, `formatDayMonthAbbrYearEs`, `formatDayMonthAbbrEs`. Elimina duplicación entre `HistoryController` y `PeriodSelector`. |
| `lib/core/utils/periods/period_filter_range_utils.dart` | `inferPeriodFilterFromRange` (deduce `PeriodFilter` de un `DateTimeRange`). Antes estaba en `HistoryController`. |
| `lib/core/utils/sales/sale_description_display.dart` | `SaleDescriptionLine`, `saleHistoryDescriptionSegment` (genera `3 und Cerveza`), `parseSaleDescription` (compatible con formato nuevo y legacy `3x Cerveza`), `saleDescriptionQuantityLabel`. |
| `lib/core/utils/sales/sale_history_product_search.dart` | `saleMatchesProductNameSearch` — búsqueda inteligente por nombre de producto en `sale.description`. |
| `lib/core/utils/sales/sales_history_category_filter.dart` | Constantes y helpers para preview/expansión de categorías en el sheet (`kSalesHistoryFilterSheetCategoryPreviewCount`, `salesHistoryFilterSheetCategoryPreview`, etc.). |

### 5. Nuevos widgets en `core`

| Widget | Ubicación | Uso |
|--------|-----------|-----|
| `LinkTextButton` | `lib/core/widgets/buttons/link_text_button.dart` | Botón de texto plano para enlaces ("Ver más", "Ver menos", "Ver todo"). Parámetro `dense` para contextos compactos. Usado en chips de categoría y en `debt_detail_scroll_content.dart`. |
| `HistorySalesEmptyList` | `lib/modules/sales/widgets/history_sales_empty_list.dart` | Estado vacío del listado de ventas (sin ventas, sin resultados de búsqueda, sin ventas para la categoría). |

### 6. Cambios en controladores y servicios

- **`HistoryController`**: `searchController`, `updateSearchQuery`, getter `visibleSales` con filtro por nombre, `periodBalanceLabel` con formato centralizado.
- **`sale_firestore_transaction_writes.dart`**: el campo `description` de nuevas ventas ahora incluye unidad abreviada (`3 und Cerveza`) vía `saleHistoryDescriptionSegment`.
- **Eliminado `HistorySalesFiltersController`**: la lógica de borrador del sheet de filtros reside ahora en el `State` de `CustomFiltersSheet`.

### 7. `PeriodSelector` mejorado

- Acepta `initialRange` e `initialPeriod` opcionales para inicializar con un estado predefinido.
- Formateo de fechas centralizado con `date_format_utils.dart`.

### 8. Reglas de UI actualizadas

| Archivo | Cambio |
|---------|--------|
| `.cursorrules` | Sección "UI y widgets" con patrón de bottom sheet, `CustomTextField`, referencias a `.mdc`. |
| `.cursor/rules/ui-custom-widgets-reuse.mdc` | Globs ampliados, referencias canónicas actualizadas, ejemplos Mal/Bien para `CustomTextField` y `RoundedDraggableSheetShell`. |
| `.cursor/rules/bottom-sheets.mdc` | **Nuevo**. Plantilla, Do's/Don'ts, referencias y checklist de cierre para bottom sheets. |

### 9. Barrels actualizados

- `lib/core/widgets/widgets.dart` → exporta `LinkTextButton` y `filters/filter.dart`.
- `lib/modules/sales/sales.dart` → actualizado con nuevas rutas.
- `lib/core/bindings.dart` → eliminado registro de `HistorySalesFiltersController`.

### 10. Otros ajustes UI

- `lib/modules/debts/widgets/debt_detail/debt_detail_scroll_content.dart` → reemplazados `TextButton` locales de "Ver todo" / "Ver más" por `LinkTextButton` de `core`.

---

## 🔍 Verificación: Módulo «Semana a semana» (`week_summary`)

### Conclusión: **NO se ve afectado** por los cambios de productos configurables ni por el nuevo formato de `description`.

### Análisis detallado

El módulo `week_summary` calcula KPIs financieros (ventas totales, CMV, márgenes, gastos, reparto sugerido) a partir de datos numéricos. **Nunca accede ni parsea `SaleModel.description`.**

**Flujo de datos del módulo:**

```
WeekSummaryController
  → WeekSummaryRepository.loadSnapshot()
    → SalesRepository.getSales()           → List<SaleModel>
    → SalesRepository.getSaleDetails()     → List<SaleDetailModel>
    → ProductRepository.fetchProductsOnce() → List<ProductModel>
    → (gastos, proveedores, deudas, cuentas)
  → WeekSummaryComposer.compose()
    → totalVentasCopFromSales()      usa SaleModel.totalFinal (int)
    → computeCmvCopFromSaleDetails() usa SaleDetailModel.unitsDeducted × ProductModel.costPerUnitFromBox
```

**Por qué no hay impacto:**

| Punto de contacto | ¿Afectado? | Razón |
|--------------------|------------|-------|
| `SaleModel.description` (nuevo formato `3 und Producto`) | No | El módulo nunca lee ni parsea `description`. Solo usa `totalFinal`. |
| `ProductModel.costPerUnitFromBox` (productos configurables) | No | El getter ya maneja productos configurables: usa `costPerBaseUnitCop` si > 0, sino calcula desde `costPerBoxCOP / effectiveUnitsPerBox`. |
| `SaleDetailModel.unitsDeducted` | No | `unitsDeducted` es un campo numérico guardado por la transacción de venta, independiente de si el producto es configurable o legacy. |
| `SaleDetailModel.productId` | No | El lookup `productsById[d.productId]` funciona igual para cualquier tipo de producto. |
| Presentaciones de venta (`sale_presentations`) | No | El módulo no distingue ni necesita saber qué presentación se vendió. Solo cuenta unidades base y costos. |

**Archivos revisados sin dependencias conflictivas:**

- `lib/modules/week_summary/controllers/week_summary_controller.dart`
- `lib/data/repositories/week_summary/week_summary_repository.dart`
- `lib/data/services/week_summary/week_summary_composer.dart`
- `lib/data/services/week_summary/week_summary_math.dart`
- `lib/data/models/week_summary/week_summary_snapshot.dart`
- Todos los widgets en `lib/modules/week_summary/widgets/`

**Búsqueda exhaustiva** de `description`, `parseSaleDescription`, `UnitType`, `presentationName`, `CartItemModel`, `stockUnits`, `configurable` en `lib/modules/week_summary/`: **cero coincidencias**.

---

## ✅ Resuelto en esta iteración (productos configurables + calidad)

### Historial de ventas

- [x] **Test E2E de `saveSale`** con línea configurable verificando el nuevo formato de `description` (`fake_cloud_firestore`). El test en `test/sales_save_and_ledger_fake_firestore_test.dart` usa `salePresentationId`, `presentationDisplayName`, `pricingMode: 'cold_only'` y ahora valida que el campo `description` contenga `und` y el nombre del producto.
- [x] **Migración visual de ventas antiguas**: `parseSaleDescription` soporta tanto el formato nuevo (`3 und Cerveza`) como el legacy (`3x Cerveza`). No se requiere script de migración en Firestore — la lectura es bidireccional.

### Productos configurables (impacto en otros módulos)

- [x] **Historial de compras UI**: `PurchaseDetailModel` ahora lee `presentation_name` de Firestore. Cuando `unit_type == 'sale_presentation'` muestra el nombre real de la presentación (ej: "Litro", "250 gramos") en vez de caer al default "Unidad". Se omite temperatura para productos configurables.
- [x] **Vista previa de compra por `sale_presentations`**: `PurchaseWeightedPreviewSection` migrada a `sale_presentations`. Calcula precios sugeridos preservando margen de ganancia original, soporta `baseUnitType` (mililitros, gramos, unidad) con labels dinámicos ("POR CAJA" / "POR LITRO" / "POR KILO"). UI rediseñada con cards de cambio de costo y tabla de precios sugeridos.
- [x] **Test E2E `saveSale`** con línea configurable (`fake_cloud_firestore`) — cubierto arriba.

---

## ❌ Pendiente / próximos pasos

### Filtros genéricos

- [ ] **Integrar `CustomFiltersSheet`** en otros módulos que puedan beneficiarse (por ejemplo, gastos operativos, historial de compras) si se requiere filtrado por periodo + categoría.
- [ ] **Filtro por método de pago**: considerar añadir una tercera sección al panel de filtros para filtrar por efectivo/banco/mixto.

### Calidad y mantenimiento

- [ ] Estandarizar `try/catch` + `FailureMapper` en servicios restantes.
- [ ] Ampliar cobertura de tests unitarios para utilidades nuevas (`sale_description_display`, `sale_history_product_search`, `date_format_utils`).

---

## 📁 Archivos eliminados en esta iteración

```
lib/modules/sales/widgets/history_sales_filter_sheet.dart        → reemplazado por core/widgets/filters/custom/custom_filters_sheet.dart
lib/modules/sales/widgets/history_sales_category_filter.dart     → reemplazado por core/widgets/filters/custom/history_sales_filter_category_chips.dart
lib/modules/sales/widgets/history_sales_category_sheet.dart      → movido a core/widgets/filters/custom/
lib/modules/sales/controllers/history_sales_filters_controller.dart → eliminado (estado integrado en CustomFiltersSheet)
```

---

## 📁 Archivos nuevos en esta iteración

```
lib/core/widgets/filters/custom/custom_filters_sheet.dart
lib/core/widgets/filters/custom/history_sales_filters_panel.dart
lib/core/widgets/filters/custom/history_sales_filter_category_chips.dart
lib/core/widgets/filters/custom/sales_history_category_chip.dart
lib/core/widgets/filters/custom/history_sales_filter_section_label.dart
lib/core/widgets/filters/custom/history_sales_category_sheet.dart
lib/core/widgets/filters/custom/history_filters.dart
lib/core/widgets/filters/filter.dart
lib/core/widgets/buttons/link_text_button.dart
lib/core/utils/formatters/date_format_utils.dart
lib/core/utils/periods/period_filter_range_utils.dart
lib/core/utils/sales/sale_description_display.dart
lib/core/utils/sales/sale_history_product_search.dart
lib/core/utils/sales/sales_history_category_filter.dart
lib/modules/sales/widgets/history_sales_empty_list.dart
.cursor/rules/bottom-sheets.mdc
```
