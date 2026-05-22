# Módulo Configurar Producto — Estado y pendientes

**Última actualización:** 21 de mayo de 2026  
**Propósito:** retomar el trabajo en otra sesión sin depender del historial del chat.

**Documentos relacionados:**

| Doc | Uso |
|-----|-----|
| [`productos_configurables_dc3bf16c.md`](productos_configurables_dc3bf16c.md) | Plan maestro, reglas de negocio, mockups |
| [`UI_IMPLEMENTACION.md`](UI_IMPLEMENTACION.md) | Matriz widget ↔ pantalla |
| [`MODULE_SPEC.md`](MODULE_SPEC.md) | Reglas de reinicio del borrador, validación |
| [`PROJECT_CONTEXT.md`](../../PROJECT_CONTEXT.md) | Contexto global del repo (§ Fase 1 productos configurables) |
| [`docs/ARCHITECTURE.md`](../ARCHITECTURE.md) | Capas Controller → Repository → Service |

---

## Resumen ejecutivo

| Área | Estado |
|------|--------|
| UI pantalla + sheet + calculadora + ganancias | ✅ |
| Persistencia Firestore (alta) | ✅ probado en app |
| Edición desde listado Productos | ✅ |
| `price_is_manual` por canal | ✅ |
| Rutas GetX | ✅ |
| Integración **venta** con `sale_presentations` | ⬜ **siguiente prioridad** |
| Compra / fiado con presentaciones configurables | ⬜ |
| Pulido UX (responsive, sheet shell unificado) | 🟡 |

---

## Lo implementado (detalle)

### Pantalla y flujo UI

- **Página:** `lib/modules/inventory/products/pages/create_product_page.dart`
  - Secciones: Datos básicos, Variación, Presentaciones, Calculadora stock, Ganancias.
  - Título dinámico: «Configurar producto» / «Editar producto».
  - Loading mientras carga producto por id en edición.
- **Controller:** `lib/modules/inventory/products/controllers/product_configure_controller.dart`
  - Borrador único GetX; validación pre-guardar; `saveProduct()` → `ProductRepository`.
  - Stock mínimo en unidad base (`minimumStockController`).
  - Edición: `editingProductId`, `loadFromProduct`, `computedStockUnits` con fallback al stock persistido si las filas de calculadora están en 0.
- **Navegación:** `lib/modules/inventory/products/navigation/configure_product_navigation.dart`
  - `openConfigureProductPage({productId, product})`
  - Alta: Inventario → **AÑADIR PRODUCTO** (`inventory_page.dart`).
  - Edición: **Productos** → tap si `product.isConfigurableProduct` (`products_page.dart`); legacy sigue en `ProductFormPage`.

### Bottom sheet presentación

- `lib/modules/inventory/products/widgets/add_presentation/add_presentation_sheet.dart`
- Sync margen ↔ precio: `lib/core/utils/products/presentation_sheet_pricing_utils.dart`
- `price_is_manual` por canal: al editar precio → manual; al editar margen → sugerido de nuevo.

### Widgets reutilizables en `core/`

- `ReadOnlyFieldLabel`, `ReadOnlyValueBox`, `LabeledReadOnlyField` (`core/widgets/fields/`)
- `IconTitleSwitchRow` (`core/widgets/tiles/`)
- `PrimaryTotalFooter` (`core/widgets/cards/`)
- `CompactNumericField` en `custom_text_field.dart`
- Colores variación frío/clima en `AppDesignTokens`

### Dominio y persistencia

- **Modelo extendido:** `lib/data/models/inventory/product_model.dart`
  - Campos v2: `description`, `categoryId`, `categoryOtherLabel`, `baseUnitType`, `sellCold`, `sellAmbient`, `pricingMode`, `costPerBaseUnitCop`, `costReferenceTemplateId`, `costReferenceInputCop`, `salePresentations`.
  - Legacy conservado: `prices`, `costPerBoxCOP`, `unitsPerBox`, márgenes target.
  - `isConfigurableProduct` ⇔ `pricing_mode` no vacío.
- **Presentaciones:** `sale_presentation_model.dart`, `sale_presentation_draft.dart`, `sale_presentation_firestore.dart` (incl. flags `price_is_manual_*`).
- **Mapper:** `lib/data/mappers/configurable_product_mapper.dart` — `fromConfigureDraft`, `inferCostReference`.
- **Repositorio:** `ProductRepository.saveProduct` (create/update por `id` vacío o no); `fetchProductById`.
- **Servicio:** `ProductFirestoreService.fetchProductById`.

### Rutas

- `Routes.CONFIGURE_PRODUCT` → `/configure_product`
- `Routes.CONFIGURE_PRODUCT_EDIT` → `/configure_product/:productId`
- `CreateProductBinding` inyecta `productId` / `ProductModel` desde `arguments` o parámetro de ruta.
- Declaradas en `lib/core/routes/app_pages.dart`.

### Comportamiento de costo y precios (cambio respecto al spec original)

- **Antes (MODULE_SPEC):** cambiar costo base vaciaba presentaciones.
- **Ahora:** si ya hay presentaciones, al confirmar costo se llama `refreshPresentationsPricesAfterCostChange` — solo actualiza canales **no** manuales.
- Cambio de **unidad base**, **referencia de costo** o **toggles** de variación sigue reiniciando presentaciones según spec.

### Tests

- `test/configurable_product_save_fake_firestore_test.dart` — alta, gramos, update + `price_is_manual_cold`
- `test/presentation_pricing_utils_test.dart` (utils de pricing)
- Ejecutar: `flutter test test/configurable_product_save_fake_firestore_test.dart`

---

## Cómo retomar (checklist rápido)

1. Leer este archivo y la sección **Pendiente** más abajo.
2. `flutter test test/configurable_product_save_fake_firestore_test.dart`
3. Probar manualmente: alta desde Inventario → guardar → editar desde Productos → cambiar costo con precio manual vs automático.
4. Siguiente tarea recomendada: **integración ventas** (ver abajo).

**Entradas de código para la siguiente fase:**

```text
lib/modules/sales/widgets/add_sale_line_sheet.dart
lib/modules/sales/widgets/add_sale_line/presentation_body.dart
lib/data/models/inventory/product_model.dart  → salePresentations, pricingUiMode
```

---

## Pendiente (priorizado)

### P0 — Integración venta (Fase 1 cierre funcional)

| Tarea | Notas |
|-------|--------|
| Selector de presentación desde `product.salePresentations` | Hoy venta usa mapa legacy `prices` + `UnitType` / temperatura fija cerveza. |
| Precio por canal según `pricing_mode` | `single` / `coldOnly` / `ambientOnly` / `dual` alinear con `ProductPricingUiMode`. |
| Cantidad × `conversion_factor` → impacto en `stockUnits` | Misma regla que calculadora de stock en configurar producto. |
| Compatibilidad productos legacy | Si `!isConfigurableProduct`, mantener flujo actual sin regresión. |

**Archivos probables a tocar:** `add_sale_line_sheet.dart`, `presentation_body.dart`, `SalesController` / repositorio si hace falta DTO de línea, tests de venta con `fake_cloud_firestore` si hay transacción.

### P1 — Compra y fiado (evolutivo Fase 1+)

| Tarea | Notas |
|-------|--------|
| Compra por `sale_presentations` | Mismo patrón que venta; promedio ponderado ya usa `costPerBoxCOP` / unidad base. |
| Fiado (`CreateDebt`) | Líneas con presentación configurable si el producto lo es. |

### P2 — UX y consistencia

| Tarea | Notas |
|-------|--------|
| `ResponsivePageWidth` / `LayoutService` en `CreateProductPage` | Checklist en `.cursor/rules/ui-custom-widgets-reuse.mdc`. |
| Sheet presentación con `RoundedDraggableSheetShell` | Plan menciona paridad con otras hojas del app. |
| FAB «Nueva Cerveza» en `products_page` | Sigue abriendo `ProductFormPage` legacy; decidir si pasa a configurable o menú dual. |

### P3 — Datos y edge cases

| Tarea | Notas |
|-------|--------|
| `stock_quantity` por presentación en Firestore | Hoy no se persiste; en edición la calculadora no reparte stock por fila (solo total `stockUnits`). |
| Productos guardados sin `cost_reference_*` | `inferCostReference` infiere desde costo base (puede no coincidir con la plantilla original). Re-guardar corrige. |
| Validación categoría Otros | Implementado 2–60 chars; verificar mensaje en UI si falta maxLength en campo. |
| Comportamiento toggles vs MODULE_SPEC | Spec: vaciar al cambiar toggles; código lo hace. Documentado en MODULE_SPEC — no cambiar sin acuerdo. |

### P4 — Tests y documentación

| Tarea | Notas |
|-------|--------|
| Test widget/controller edición | Opcional: fake repo + `loadFromProduct`. |
| Test integración venta con `sale_presentations` | Cuando exista el código. |
| Actualizar YAML frontmatter en `productos_configurables_dc3bf16c.md` | Varios `todos` siguen `in_progress` pero UI ya está hecha. |

---

## Qué NO hacer en la próxima sesión (fuera de Fase 1)

- Presentaciones avanzadas kg/L/galón global en Firestore (Fase 3 del plan).
- Cambiar `payment_splits` o reportes/dashboard.
- Migrar todos los productos legacy a configurable automáticamente.

---

## Mapa de archivos clave

```text
lib/modules/inventory/products/
  controllers/product_configure_controller.dart
  pages/create_product_page.dart
  navigation/configure_product_navigation.dart
  widgets/… (cards, add_presentation/)

lib/data/
  models/inventory/product_model.dart
  models/inventory/sale_presentation_*.dart
  mappers/configurable_product_mapper.dart
  repositories/inventory/producto_repository.dart
  services/inventory/product_firestore_service.dart

lib/core/
  routes/app_pages.dart          # CONFIGURE_PRODUCT*
  bindings.dart                  # CreateProductBinding
  utils/products/presentation_pricing_utils.dart
  utils/products/presentation_sheet_pricing_utils.dart
  catalog/product_*_catalog.dart

test/
  configurable_product_save_fake_firestore_test.dart
  presentation_pricing_utils_test.dart
```

---

## Historial de hitos (sesiones)

| Fecha | Hito |
|-------|------|
| 2026-05 (previo) | UI Fase 1, utils pricing, widgets core, stock mínimo, documentación `///` |
| 2026-05-21 | Persistencia Firestore alta (`ConfigurableProductMapper`, tests fake Firestore) |
| 2026-05-21 | Edición, rutas, `price_is_manual`, referencia de costo, refresh precios al cambiar costo |

---

## Enlaces rápidos de prueba manual

1. **Alta:** Home → Inventario → AÑADIR PRODUCTO → completar → Guardar.
2. **Edición:** Home → Productos → tap producto con `pricing_mode` → Editar → Actualizar.
3. **Firestore (developer):** colección `pruebas_products` o `products` según flavor; campos `sale_presentations`, `pricing_mode`, `cost_per_base_unit_cop`, `price_is_manual_*` dentro de cada presentación.
