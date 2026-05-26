# MODULE_SPEC — Configurar Producto (Fase 1)

Reglas de visibilidad, pricing y borrador. Complementa [`productos_configurables_dc3bf16c.md`](productos_configurables_dc3bf16c.md) y [`UI_IMPLEMENTACION.md`](UI_IMPLEMENTACION.md).

**Última actualización:** 2026-05-21

## Modos de precio (`ProductPricingUiMode`)

| `sell_cold` | `sell_ambient` | Modo | Firestore `pricing_mode` |
|:-----------:|:--------------:|------|--------------------------|
| false | false | `single` | `single` |
| true | false | `coldOnly` | `cold_only` |
| false | true | `ambientOnly` | `ambient_only` |
| true | true | `dual` | `dual` |

Implementación: `lib/data/models/inventory/product_pricing_ui_mode.dart` (`productPricingUiMode`, `pricingModeFirestoreValue`).

## Visibilidad UI

- **Sheet:** márgenes y tarjetas Dynamic Pricing según modo.
- **Lista (`SalesPresentationCard`):** filas conversión + costo present.; precios en fila según toggles; precio único si modo `single`.
- **Ganancias (`PresentationProfitsCard`):** solo lectura; tabla por presentación y canal.

## Costo del producto (datos básicos)

1. **Costo referido a** — plantilla del catálogo (`unidad`, `sixpack`, `caja`, … / gramos, litro, …).
2. **Costo ingresado (COP)** — valor capturado para esa presentación de referencia (label dinámico: `COSTO POR CAJA (COP)`, etc.).
3. **Unidades en la caja (costo)** — solo si referencia = `caja` (id `caja`); default **24**; define el divisor al normalizar y el factor de plantilla «Caja» en catálogo/modal.
4. **Costo por unidad base** (derivado, no se escribe a mano):

```text
cost_per_base = round_2dec(costo_ingresado ÷ factor_referencia)
```

5. **Costo por presentación** (cualquier ítem agregado):

```text
costo_presentacion = round(cost_per_base × conversion_factor)
```

Utilidades: `lib/core/utils/products/presentation_pricing_utils.dart` (`costPerBaseUnitFromPresentationCost`, `presentationCostCop`, `presentationChannelProfits`).

Formato costo en UI: `toCOPCost` (2 decimales cuando aplica) en `lib/core/extensions/currency_extension.dart`.

## Fórmulas (Fase 1)

- Precio sugerido: `ProductModel.suggestedPriceFromCostAndMarginPercent`.
- `margen_est_%`: `(precio − costo_presentación) / precio × 100`.
- **Margen prom. (sheet):** promedio COP de márgenes brutos por canal activo con precio > 0.

## Reinicio del borrador (presentaciones + stock)

Se vacían `presentations[]` y cantidades de stock al cambiar:

**Datos básicos** (además, unidad base / referencia de costo reinician toggles frío y clima a OFF):

- Unidad base
- Costo referido a
- Costo ingresado (al salir del campo, si el valor COP cambió)
- Unidades en la caja (al salir del campo, si referencia = caja)

**Atributos de variación** (toggles se mantienen; solo se borran presentaciones y stock):

- Venta frío ON/OFF
- Venta clima ON/OFF

## Stock inicial

- `stock_units = Σ (cantidad × conversion_factor)` en unidad base.
- `CalculateStockCard`: una fila por presentación en `presentations`.
- **Stock mínimo** (`minimumStockController`): entero en la misma unidad base; persiste como `minimumThreshold` en `ProductModel`. Obligatorio > 0 al guardar. Se reinicia al vaciar presentaciones / cambiar unidad base.

## Validación al guardar (`ProductConfigureController.validateForSave`)

1. Nombre no vacío.
2. Si `category_id == otros` → `category_other_label` trim ≥ 2.
3. ≥ 1 presentación.
4. Costo ingresado > 0 y `cost_per_base` derivado > 0.
5. Si costo referido = caja → `units_per_box` ≥ 1.
6. Precios > 0 según modo activo por presentación.
7. Stock mínimo en unidad base > 0.

**Persistencia Firestore:** `saveProduct` → [ConfigurableProductMapper] + [ProductRepository.saveProduct]. Campos v2 en `products` (`category_id`, `base_unit_type`, `pricing_mode`, `cost_per_base_unit_cop`, `sale_presentations[]`, `minimumThreshold`, …) y mapa legacy `prices` / `costPerBoxCOP` para compatibilidad.

## Catálogos y core

| Pieza | Ruta |
|-------|------|
| Categorías (10 + otros) | `lib/core/catalog/product_category_catalog.dart` |
| Unidad base | `lib/core/catalog/product_base_unit_catalog.dart` |
| Plantillas presentación | `widgets/add_presentation/presentation_template_catalog.dart` |
| Pricing utils | `lib/core/utils/products/presentation_pricing_utils.dart` |

## Modelos borrador

| Modelo | Ruta |
|--------|------|
| `SalePresentationModel` | `lib/data/models/inventory/sale_presentation_model.dart` |
| `SalePresentationDraft` | `lib/data/models/inventory/sale_presentation_draft.dart` |

## Controlador y navegación

- `ProductConfigureController` — borrador único GetX.
- `CreateProductBinding` en `lib/core/bindings.dart`.
- Entrada: `InventoryPage` → `Get.to(CreateProductPage(), binding: CreateProductBinding())` (ruta dedicada en `app_pages` opcional / pendiente registro formal).
