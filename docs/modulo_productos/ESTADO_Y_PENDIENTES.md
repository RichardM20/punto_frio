# Módulo Configurar Producto — Estado y pendientes

**Última actualización:** 22 de mayo de 2026 (compra + fiado configurables, docs y push)  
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
| Persistencia Firestore (alta/edición) | ✅ |
| Edición desde listado Productos | ✅ |
| `price_is_manual` + `stock_quantity` por presentación | ✅ |
| Rutas GetX + binding alta limpia | ✅ |
| **Alta principal** (Inventario + FAB Productos) | ✅ |
| Integración **venta** | ✅ |
| Edición: dropdown costo + calculadora stock visual | ✅ (22-may) |
| Compra con `sale_presentations` | ✅ sheet unificado (config + legacy tarjetas), carrito, Firestore |
| Fiado con `sale_presentations` | ✅ `AddDebtLineSheet`, salto si 1 presentación, Firestore |
| Resumen compra: costo/precios al confirmar | ✅ (legacy `costPerBoxCOP`; configurable sin recálculo `sale_presentations` aún) |
| Pulido UX (responsive, sheet shell unificado) | 🟡 |
| **Legacy** `ProductFormPage` / compra `UnitType` | 🟡 solo datos sin `pricing_mode` o UI compra legacy en tarjetas |

---

## ¿Configurable ya es el flujo principal?

**Sí en producto, venta, compra y fiado (alta de líneas).** Legacy solo para productos sin `pricing_mode` y lectura de fiados/compras antiguos.

| Flujo | Principal configurable | Notas |
|-------|------------------------|-------|
| Alta producto | ✅ | Inventario + FAB Productos → `openConfigureProductPage` |
| Editar producto | ✅ | Tap con `pricing_mode`; legacy → `ProductFormPage` |
| Venta | ✅ | Sheet, `soleSalePresentationPick`, carrito, resumen, Firestore |
| Compra | ✅ | `openAddPurchaseLineSheet` (tarjetas); legacy cerveza mismas tarjetas |
| Fiado | ✅ | Solo productos configurables; `soleSalePresentationPick` → cantidad/precio |
| Inventario / tarjeta grid | 🟡 | Mismo `CardInventoryProduct`; sin badge “configurable” |

**Evolutivo Fase 1+:** vista previa compra con precios por `sale_presentations`; badge en grid; test E2E venta configurable.

---

## Estrategia: configurable como flujo principal

| Entrada | Comportamiento | Estado |
|---------|----------------|--------|
| Inventario → **AÑADIR PRODUCTO** | `openConfigureProductPage()` | ✅ |
| Productos → FAB **Añadir producto** | `openConfigureProductPage(arguments: null)` | ✅ |
| Productos → tap tarjeta | Configurable → editar; sin `pricing_mode` → legacy | ✅ |
| Ventas → agregar línea | `sale_presentations` si `isConfigurableProduct` | ✅ |
| Compras → agregar línea | `openAddPurchaseLineSheet` (único modal) | ✅ |
| Fiados → agregar línea | `AddDebtLineSheet` + picker configurable | ✅ |

**Conservar** `Routes.PRODUCTFORMPAGE` para datos antiguos. **No** migración masiva automática legacy → configurable.

---

## Lo implementado (detalle)

### Pantalla y flujo UI

- **Página:** `create_product_page.dart` — 5 secciones; título Configurar / Editar.
- **Controller:** `product_configure_controller.dart` — borrador, validación, `saveProduct`, `loadFromProduct`, `hydratePresentationStockFromTotal` al editar.
- **Binding:** `CreateProductBinding` — borra controlador previo, `Get.put` fresco; en alta ignora `arguments` de ediciones anteriores.
- **Navegación:** `configure_product_navigation.dart` — alta con `arguments: null`.

### Correcciones edición (2026-05-22)

| Problema | Solución |
|----------|----------|
| FAB alta abría borrador de edición | `CreateProductBinding` + `arguments: null` en alta |
| Crash dropdown «Costo referido a» (`unidad` en ml/g) | `normalizeCostReferenceTemplateId` + `inferCostReference` |
| Calculadora solo mostraba total, filas en 0 | `stock_quantity` en Firestore + `hydratePresentationStockFromTotal` (reparto por presentación) |

### Bottom sheet presentación

- `add_presentation_sheet.dart`, `presentation_sheet_pricing_utils.dart`, `price_is_manual_*`.

### Dominio y persistencia

- `product_model.dart` v2, `sale_presentation_firestore.dart` (precios + **`stock_quantity`**).
- `configurable_product_mapper.dart` — `fromConfigureDraft`, `inferCostReference` normalizado.
- `ProductRepository` / `ProductFirestoreService`.

### Integración ventas

| Pieza | Archivo |
|-------|---------|
| Línea / quick-add | `configurable_sale_line_utils.dart` |
| Cantidades carrito | `cart_line_quantity_utils.dart` |
| UI | `add_sale_line_sheet.dart`, `build_cart_item.dart`, `sales_summary.dart`, `sale_business_date_row.dart` |
| Persistencia detalle | `sale_presentation_id`, `unit_type: sale_presentation` |
| Tests | `configurable_sale_line_utils_test.dart`, `cart_line_quantity_utils_test.dart` |

### Tests recomendados

```bash
flutter test \
  test/configurable_product_save_fake_firestore_test.dart \
  test/configurable_sale_line_utils_test.dart \
  test/cart_line_quantity_utils_test.dart \
  test/presentation_pricing_utils_test.dart
```

---

## Pendiente (priorizado)

### P0 — Venta (casi cerrado)

| Tarea | Estado |
|-------|--------|
| Sheet, carrito, resumen, Firestore | ✅ |
| Tests utils | ✅ `configurable_sale_line_utils`, `cart_line_quantity_utils` |
| Test E2E `saveSale` línea configurable | ⬜ |
| Historial detalle (`historyDetailMetaLine` + `sale_presentation`) | ✅ `sale_detail_model.dart` |

### P0b — Producto principal (cerrado salvo opcionales)

| Tarea | Estado |
|-------|--------|
| FAB / Inventario → configurable | ✅ |
| Binding alta sin estado residual | ✅ |
| Dropdown costo en edición ml/g | ✅ |
| `stock_quantity` + reparto visual calculadora | ✅ |
| Badge «Configurable» en tarjeta | ⬜ opcional |
| Migración asistida legacy → configurable | ⬜ opcional (fuera Fase 1) |

### P1 — Operación completa como principal

| Tarea | Estado |
|-------|--------|
| **Compra** por `sale_presentations` | ✅ `configurable_purchase_line_utils`, `add_purchase_line_sheet`, UI `purchase_page` |
| **Fiado** con presentación configurable | ✅ |
| Historial compra detalle `sale_presentation` en UI | 🟡 Firestore escribe campos; revisar `PurchaseDetailModel` |

### Compra (implementado 22-may)

| Pieza | Archivo |
|-------|---------|
| Utils | `configurable_purchase_line_utils.dart` |
| Sheet | `add_purchase_line_sheet.dart`, `configurable_purchase_presentation_body.dart`, `legacy_purchase_presentation_body.dart`, `purchase_presentation_option_row.dart` |
| UI lista | `purchase_page.dart`, `purchase_product_list.dart`, `purchase_product_card.dart` |
| Resumen | `detail_sumary_cart.dart` — `PurchaseWeightedPreviewSection`, pagos `OutlinedPrimaryButton` |
| Firestore | `purchase_firestore_service.dart` — `unit_type: sale_presentation` en detalle |
| Eliminado | `add_purchase_product.dart` (diálogo legacy) |

### Fiado (implementado 22-may)

| Pieza | Archivo |
|-------|---------|
| Utils | `debt_line_display_utils.dart`, reutiliza `configurable_sale_line_utils` (`soleSalePresentationPick`) |
| Alta línea | `add_debt_line_sheet.dart` — temp (dual) → presentación o **salto directo** si 1 pick → cantidad + precio pactado |
| Picker producto | `create_debt_dialogs.dart` — solo `isConfigurableSaleProduct` |
| Modelo | `create_debt_line_input.dart`, `debt_line_model.dart`, `createDebtLineFirestorePayload` |
| Firestore | `debt_firestore_service.dart` — líneas `sale_presentation`; liquidación `cartItemFromDebtLine` |
| Tests | `debt_flow_fake_firestore_test.dart` (configurable ml / litro) |

### P2 — UX

| Tarea | Estado |
|-------|--------|
| `LayoutService` en `CreateProductPage` | ⬜ |
| Sheet presentación → `RoundedDraggableSheetShell` | ⬜ |
| Resumen venta marca Blue Chip | ✅ |

### P3 — Datos

| Tarea | Estado |
|-------|--------|
| `stock_quantity` en Firestore | ✅ |
| Reparto legacy sin desglose (varias presentaciones) | ✅ heurística; guardar corrige desglose real |
| `cost_reference_*` inferido en docs viejos | 🟡 re-guardar |
| Toggles vs MODULE_SPEC | ✅ documentado |

### P4 — Tests / docs

| Tarea | Estado |
|-------|--------|
| Test `saveSale` configurable Firestore | ⬜ |
| Test controller `loadFromProduct` + hydrate | ⬜ opcional |
| Plan maestro YAML | ✅ |
| Este handoff + `PROJECT_CONTEXT` | ✅ esta revisión |

---

## Qué NO hacer (fuera de Fase 1)

- Presentaciones globales kg/L/galón (Fase 3).
- Cambiar `payment_splits` o dashboard.
- Migración automática masiva de todos los legacy.

---

## Mapa de archivos clave

```text
lib/modules/inventory/products/
  controllers/product_configure_controller.dart
  pages/create_product_page.dart
  navigation/configure_product_navigation.dart
  widgets/basic_data_card.dart
  widgets/calculate_stock_card.dart
  widgets/add_presentation/

lib/core/bindings.dart                    # CreateProductBinding
lib/core/utils/products/
  presentation_pricing_utils.dart
  configurable_sale_line_utils.dart
  configurable_purchase_line_utils.dart
  cart_line_quantity_utils.dart
  debt_line_display_utils.dart

lib/modules/purchase/widgets/add_purchase_line/…
lib/modules/debts/widgets/add_debt_line_sheet.dart

lib/data/models/debt/create_debt_line_input.dart
lib/data/services/debt/debt_firestore_service.dart

test/
  configurable_product_save_fake_firestore_test.dart
  presentation_pricing_utils_test.dart
  configurable_sale_line_utils_test.dart
  configurable_purchase_line_utils_test.dart
  cart_line_quantity_utils_test.dart
  debt_flow_fake_firestore_test.dart
```

---

## Historial de hitos

| Fecha | Hito |
|-------|------|
| 2026-05-21 | Persistencia, edición, venta integrada |
| 2026-05-22 | UI resumen venta; FAB configurable; docs |
| 2026-05-22 | Fix alta/edición binding; dropdown costo; `stock_quantity` + hydrate calculadora |
| 2026-05-22 | Compra configurable + UI `PurchasePage` (tarjetas, sheet, detalle Firestore) |
| 2026-05-22 | Compra legacy UI = tarjetas (`purchase_presentation_option_row`); resumen compra botón pagos |
| 2026-05-22 | Fiado configurable; 1 presentación → cantidad/precio sin pantalla intermedia |

---

## Prueba manual (checklist)

- [ ] Alta desde Productos (formulario vacío, no edición fantasma).
- [ ] Editar producto ml/g sin crash en «Costo referido a».
- [ ] Calculadora: cada presentación con cantidad; total = Σ(qty × factor).
- [ ] Guardar y reabrir: mismas cantidades por fila (`stock_quantity`).
- [ ] Venta configurable → resumen → confirmar.
- [ ] Compra configurable y legacy (tarjetas) → resumen → métodos de pago → cargar inventario.
- [ ] Fiado: producto con 1 presentación → directo cantidad/precio; con varias → tarjetas.
- [ ] Legacy sin `pricing_mode` sigue abriendo `ProductFormPage`.

---

## Enlaces rápidos

1. Alta: Inventario o Productos → **Añadir producto**.
2. Edición: tap producto con `pricing_mode`.
3. Firestore: `sale_presentations[]`, `stock_quantity`, `pricing_mode`, `cost_per_base_unit_cop`.
