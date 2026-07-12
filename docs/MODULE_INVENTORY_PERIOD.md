# Módulo «Arqueo de inventario» (`inventory_period/`)

Documentación de producto e implementación del arqueo de inventario. Normas técnicas: [`ARCHITECTURE.md`](ARCHITECTURE.md). Contexto global: [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md).

---

## Objetivo de producto

Contar el inventario **físico** por producto y compararlo contra el **stock que la app tiene registrado** (`stockUnits`), en un solo paso («arqueo instantáneo»). El resultado estima el **faltante** por producto y su valor económico, y **deja el stock del catálogo igual al conteo físico**.

- **No usa ventas/fiados del sistema** para el cálculo (arqueo directo físico vs. app).
- **No suma compras** en este flujo (`purchased = 0`).
- **Infiere unidades faltantes** por producto: `enApp − físico`.
- Estima **ingreso**, **CMV** y **utilidad neta** del faltante (margen bruto − descuento del periodo).
- **Sí actualiza** `products.stockUnits` al conteo físico al guardar.

> Nota: el modelo de datos conserva el esquema de «periodo» (`opening`/`purchased`/`closing`, estados `open`/`closed`). En el arqueo instantáneo el periodo se crea directamente **cerrado** con `opened_at == closed_at` e `is_instant_count: true`. El antiguo flujo de dos pasos (`openPeriod`/`closePeriod`, con agregación de compras) fue **eliminado**; solo existe el arqueo instantáneo.

---

## Entrada y rutas

| Destino | Ruta (`Routes`) | Origen habitual |
|--------|-----------------|-----------------|
| Arqueo de inventario (pantalla principal + resumen/historial) | `INVENTORY_PERIOD` | **Inventario** → acciones rápidas → **Arqueo de inventario** |
| Conteo físico por producto | `INVENTORY_PERIOD_COUNT` | Se abre automáticamente al entrar a `INVENTORY_PERIOD` (o desde el CTA «Hacer arqueo») |

Binding: `InventoryPeriodBinding` en `lib/core/bindings.dart`, registrado en **ambas** rutas (`INVENTORY_PERIOD` e `INVENTORY_PERIOD_COUNT`) para que un deep link directo al conteo no falle. El binding es idempotente (`Get.isRegistered` en repositorio y controller), así que navegar padre → conteo reutiliza la misma instancia. Permiso: `AppPermission.viewInventoryPeriod` (dueño por defecto; ambas rutas con `ownerOnlyMiddleware`).

---

## Flujo de UI

1. **Al entrar** — si hay productos y no hay resumen activo, se abre automáticamente el conteo físico (`InventoryPeriodProductCountPage`).
2. **Conteo** — un campo por producto **precargado con el stock actual de la app**; buscador, botón «Copiar del stock» y contador de productos con valor. El usuario ingresa lo que tiene **físicamente**.
3. **Descuento del periodo** (opcional) — inline en web; hoja previa a confirmar en móvil.
4. **Guardar arqueo** — compara físico vs. app, persiste el arqueo cerrado y actualiza el stock.
5. **Resumen** — KPIs económicos del faltante (grid mobile 2 cols / web 4 cols) + tabla **«Diferencias por producto»**; aviso si hay **sobrantes** (físico > app).
6. **Historial / sin arqueo activo** — si se cancela el conteo, queda la vista con historial de cierres y CTA «Hacer arqueo».

---

## Cálculo (por producto) — `inventory_period_math.dart`

- `inferredSold = opening + purchased − closing`; en instantáneo `purchased = 0` ⇒ `inferredSold = enApp − físico`.
- `inferredSold < 0` (físico > app) ⇒ **anomalía/sobrante**: no suma ingreso ni CMV (`sellableUnits = max(0, inferredSold)`).
- **Precio de referencia**: presentación de menor factor de conversión (solo productos configurables); `precioPresentación ÷ factor`.
- **Costo unitario**: `product.costPerUnitFromBox`.
- **Totales**: ingreso/CMV sumados; unidades faltantes suman solo `inferredSold > 0`; `bruto = ingreso − CMV`; `neto = bruto − descuento` (descuento acotado ≥ 0).
- **KPIs mostrados**: unidades faltantes, ingreso, CMV, margen bruto, descuento, utilidad neta.
- **Diferencias**: filas donde `físico != enApp`, `diferencia = físico − enApp` (negativa = faltante, positiva = sobrante), ordenadas por magnitud.

---

## Capas de datos

```
InventoryPeriodController → InventoryPeriodRepository
  → InventoryPeriodFirestoreService
  → ProductRepository (stock actual + actualización de stockUnits)
  → InventoryPeriodComposer + inventory_period_math
```

Flujo de guardado: `submitInstantCount` (controller) → `performInstantCount` (repository) → `saveInstantCount` (service, `WriteBatch`).

---

## Firestore

| Colección | Uso |
|-----------|-----|
| `inventory_periods` | Cabecera del arqueo. En instantáneo se crea directamente `status: closed` con `is_instant_count: true` y `opened_at == closed_at`. |
| `inventory_periods/{id}/lines` | Una línea por `product_id` con conteos (`opening_units`, `closing_units`, `purchased_units`), `inferred_sold_units` y montos inferidos. |
| `products/{id}` | El guardado actualiza `stockUnits` al conteo físico (merge) en el **mismo `WriteBatch`**. |

Reglas sugeridas: [`firestore_rules_inventory_periods.md`](firestore_rules_inventory_periods.md).

---

## Tests

- `test/inventory_period_math_test.dart` — matemática pura (faltante/margen, anomalía, descuento, días).
- `test/inventory_period_composer_test.dart` — `composeLines` / `composeSnapshot`.
- `test/inventory_period_fake_firestore_test.dart` — servicio con `fake_cloud_firestore`, incluye `saveInstantCount` (crea arqueo cerrado + actualiza `stockUnits`).
- `test/inventory_period_summary_widget_test.dart` — resumen mobile sin overflow.
- `test/inventory_period_idle_widget_test.dart` — estado sin arqueo (CTA «Hacer arqueo»).
