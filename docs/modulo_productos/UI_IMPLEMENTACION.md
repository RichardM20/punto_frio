# UI — Módulo Configurar Producto (implementación actual)

Documentación del trabajo en **`lib/modules/inventory/products/`**, alineado a mockups en esta carpeta y al plan [`productos_configurables_dc3bf16c.md`](productos_configurables_dc3bf16c.md).

**Última actualización:** 2026-05-22

---

## Referencia visual

| Archivo | Contenido |
|---------|-----------|
| [`principal_page.png`](principal_page.png) | Pantalla principal (scroll) |
| [`botton_sheet_desing.png`](botton_sheet_desing.png) | Bottom sheet — parte superior |
| [`botton_shett_scroll.png`](botton_shett_scroll.png) | Sheet — resumen + botones |

---

## Pantalla contenedora

| Elemento | Implementación | Estado |
|----------|----------------|--------|
| Página | `CreateProductPage` (`create_product_page.dart`) | ✅ |
| Estado | `ProductConfigureController` (GetX) | ✅ |
| Navegación | `InventoryPage`, `ProductsPage` FAB, rutas `CONFIGURE_PRODUCT*` + `CreateProductBinding` | ✅ |
| Secciones | 5 `ExpandableSectionCard` en `core/widgets/cards/expandable_section_card.dart` | ✅ |
| Guardar | `PrimaryButton` → `validateForSave` → Firestore | ✅ |

**Secciones (orden):**

1. Datos básicos (expandida por defecto)
2. Atributos de variación
3. Presentaciones de venta (título dinámico + AÑADIR)
4. Calculadora de stock
5. Ganancias por presentación (informativa)

---

## Estructura de archivos

```
lib/modules/inventory/products/
├── controllers/
│   └── product_configure_controller.dart
├── pages/
│   └── create_product_page.dart
├── product.dart
└── widgets/
    ├── basic_data_card.dart
    ├── variation_atributes_card.dart
    ├── list_presentation_card.dart
    ├── sales_presentation_card.dart
    ├── calculate_stock_card.dart
    ├── presentation_profits_card.dart
    └── add_presentation/
        ├── presentation_template_catalog.dart
        ├── add_presentation_sheet.dart
        ├── add_presentation_sheet_header.dart
        ├── add_presentation_sheet_theme.dart
        ├── add_presentation_pricing_card.dart
        ├── add_presentation_dynamic_pricing_section.dart
        └── add_presentation_cost_summary_bar.dart

lib/core/
├── catalog/                    # categorías, unidad base
├── utils/products/
│   ├── presentation_pricing_utils.dart      # costo, márgenes, ganancias, stock
│   └── presentation_sheet_pricing_utils.dart # sync margen ↔ precio del bottom sheet
└── widgets/cards/
    ├── card_section_header.dart
    └── expandable_section_card.dart
```

---

## 1. Datos básicos — `BasicDataCard`

| Elemento | Estado |
|----------|--------|
| Nombre, descripción | ✅ Controllers en `ProductConfigureController` |
| Categoría (10 + otros) | ✅ `kProductCategories` (`core/catalog`) |
| Otros → texto libre | ✅ Visible si `category_id == otros` |
| Unidad base (`unidad` / `gramos` / `mililitros`) | ✅ |
| Costo referido a (plantilla) | ✅ Dropdown `presentationCatalog` |
| Costo COP (label dinámico por plantilla) | ✅ `costInputLabel` |
| Unidades en la caja (costo) | ✅ Solo si referencia = **Caja**; default 24 |
| Hint costo base | ✅ `≈ $X por unidad/gramo/ml (base inventario)` |
| Reinicio al cambiar costo / unidad base / referencia | ✅ Ver `MODULE_SPEC.md` |

---

## 2. Atributos de variación — `VariationAttributesCard`

| Elemento | Estado |
|----------|--------|
| Toggles frío / clima | ✅ `sellCold` / `sellAmbient` en controller |
| Modo precio derivado | ✅ `pricingUiMode` |
| Reinicio al cambiar toggles | ✅ Vacía presentaciones y stock (modo precio distinto) |

---

## 3. Presentaciones — `ListPresentationCard` + `SalesPresentationCard`

| Elemento | Estado |
|----------|--------|
| Lista reactiva `presentations` | ✅ |
| AÑADIR → `openAddPresentationSheet()` | ✅ |
| Tarjeta: nombre, conversión + costo present. (fila) | ✅ |
| Tarjeta: precios fría/clima/único (fila) | ✅ |
| Eliminar presentación | ✅ |
| Título sección dinámico | ✅ `presentationsSectionTitleValue` |
| Editar presentación (reabrir sheet) | ✅ Icono lápiz → `openAddPresentationSheet(editIndex:)` |

### Sheet — `AddPresentationSheet`

| Elemento | Estado |
|----------|--------|
| Catálogo por `base_unit_type` + `unitsPerBox` para caja | ✅ |
| Primera plantilla seleccionada al abrir | ✅ |
| Factor editable; prefill al elegir plantilla | ✅ |
| Márgenes → precios sugeridos | ✅ `suggestedPricesFromMarginPercents` |
| Precio manual → margen % (campos y «MARGEN EST.») | ✅ `marginPercentsFromSalePrices` |
| Lógica en `core/utils/products/presentation_sheet_pricing_utils.dart` | ✅ UI solo lee/escribe controllers |
| Resumen costo present. + margen prom. COP | ✅ |
| Confirmar → `addPresentationFromDraft` | ✅ |
| `price_is_manual` por canal | ✅ Firestore + sheet; recálculo al cambiar costo base |

---

## 4. Calculadora de stock — `CalculateStockCard`

| Elemento | Estado |
|----------|--------|
| Una fila por presentación en `presentations` | ✅ |
| `Σ(cantidad × factor)` → total en pie azul | ✅ |
| Sufijo según unidad base | ✅ |
| Vacío si no hay presentaciones | ✅ |
| Stock mínimo en unidad base (`minimumStockController`) | ✅ Label dinámico; `CompactNumericField` |

---

## 5. Ganancias por presentación — `PresentationProfitsCard`

Vista **solo informativa** (no edita datos).

| Elemento | Estado |
|----------|--------|
| Una card por presentación | ✅ |
| Columnas: Canal / Precio de venta / Ganancia bruta / Margen % | ✅ |
| Tooltips en % (fórmula margen) | ✅ |
| Vacío sin presentaciones o sin costo base | ✅ |
| Cálculo | ✅ `presentationChannelProfits` |

---

## Widgets `core/` usados

| Widget | Uso |
|--------|-----|
| `ExpandableSectionCard` | Secciones colapsables en la página |
| `CardSectionHeader` | (legacy en algunas cards internas) |
| `CustomTextField` / `PriceInputField` / `CustomDropdownHideUnderline` | Formularios |
| `PrimaryButton` | Guardar producto y sheet |
| `CustomSnackbar` | Validación sheet / guardar |

---

## Matriz plan ↔ implementación

| Requisito | Estado |
|-----------|--------|
| Controller + borrador único | ✅ |
| Catálogos Fase 1 en `core/catalog` | ✅ |
| Costo por presentación de referencia + caja configurable (costo) | ✅ |
| Costo base 2 decimales + costo present. redondeado | ✅ |
| Toggles → modos precio | ✅ |
| Lista + sheet + stock dinámico | ✅ |
| `stock_quantity` Firestore + hydrate al editar | ✅ |
| Binding alta (`CreateProductBinding` sin borrador residual) | ✅ |
| Dropdown costo referido (`normalizeCostReferenceTemplateId`) | ✅ |
| Ganancias informativas | ✅ |
| Validación pre-guardar | ✅ |
| Persistencia Firestore `ProductModel` v2 | ✅ alta y edición (`saveProduct` con `id`) |
| Rutas `CONFIGURE_PRODUCT` / `CONFIGURE_PRODUCT_EDIT` | ✅ |
| Edición desde listado (`isConfigurableProduct`) | ✅ `openConfigureProductPage` |
| Venta con `sale_presentations` | ✅ |
| Alta principal (FAB Productos + Inventario) | ✅ `openConfigureProductPage` |
| Resumen venta (carrito, fecha, pagos) | ✅ `sales_summary`, `build_cart_item`, `sale_business_date_row` |
| Compra por `sale_presentations` | ✅ `AddPurchaseLineSheet`, tarjetas config + legacy |
| Fiado por presentaciones | ✅ `AddDebtLineSheet`, salto si una presentación |
| Legacy `ProductFormPage` | Solo edición productos sin `pricing_mode` |

### Fiado — widgets

| Widget | Rol |
|--------|-----|
| `create_debt_dialogs.dart` | Picker solo configurables → abre sheet |
| `add_debt_line_sheet.dart` | Temperatura (dual) → presentación o detalle → cantidad + precio pactado |
| `create_debt_draft_line_card.dart` | Borrador con `createDebtLineSubtitle` |

---

## Próximo paso recomendado

**Retomar trabajo:** [`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md).

Prioridad (P1): historial compra UI configurable; vista previa compra por `sale_presentations`; **filtro por categoría en historial ventas** (`HistoryPage`, `HistoryController`); test E2E venta; pulido responsive sheets.

---

## Enlaces

- **Handoff:** [`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md)
- Plan maestro: [`productos_configurables_dc3bf16c.md`](productos_configurables_dc3bf16c.md)
- Reglas: [`MODULE_SPEC.md`](MODULE_SPEC.md)
- Arquitectura: [`docs/ARCHITECTURE.md`](../ARCHITECTURE.md)
