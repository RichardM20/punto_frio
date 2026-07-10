# Módulo «Arqueo de inventario» (`inventory_period/`)

Documentación de producto e implementación del arqueo de inventario por periodos. Normas técnicas: [`ARCHITECTURE.md`](ARCHITECTURE.md). Contexto global: [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md).

---

## Objetivo de producto

Comparar inventario **inicial** vs **final** (conteo físico por producto) en un periodo que inicia al abrir el arqueo y termina al cerrarlo, teniendo en cuenta las **compras** registradas en la app en ese rango.

- **No usa ventas/fiados del sistema** para el cálculo principal.
- **Infiere unidades vendidas** por producto: `inicial + compras − final`.
- Estima **ingreso**, **CMV** y **utilidad neta** (margen bruto − descuento del periodo).
- **No modifica** `stockUnits` del catálogo (arqueo analítico).

---

## Entrada y rutas

| Destino | Ruta (`Routes`) | Origen habitual |
|--------|-----------------|-----------------|
| Arqueo de inventario | `INVENTORY_PERIOD` | **Inventario** → acciones rápidas → **Arqueo de inventario** |

Binding: `InventoryPeriodBinding` en `lib/core/bindings.dart`. Permiso: `AppPermission.viewInventoryPeriod` (dueño por defecto).

---

## Flujo de UI

1. **Sin periodo abierto** — CTA «Iniciar arqueo», historial de cierres.
2. **Periodo abierto** — preview de compras del rango, CTA «Cerrar arqueo».
3. **Cierre** — sheet con conteo final por producto + descuento del periodo.
4. **Resumen** — KPIs en grid (mobile 2 cols / web 4 cols).

---

## Capas de datos

```
InventoryPeriodController → InventoryPeriodRepository
  → InventoryPeriodFirestoreService
  → PurchaseRepository / ProductRepository
  → InventoryPeriodComposer + inventory_period_math
```

---

## Firestore

| Colección | Uso |
|-----------|-----|
| `inventory_periods` | Cabecera del periodo (`open` / `closed`) |
| `inventory_periods/{id}/lines` | Línea por `product_id` |

Reglas sugeridas: [`firestore_rules_inventory_periods.md`](firestore_rules_inventory_periods.md).

---

## Tests

- `test/inventory_period_math_test.dart`
- `test/inventory_period_composer_test.dart`
- `test/inventory_period_fake_firestore_test.dart`
