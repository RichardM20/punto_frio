# Módulo Extractos trimestrales

Exportación PDF de **ventas** y **compras** por trimestre calendario (T1 ene–mar … T4 oct–dic).

## Rutas (GetX)

| Ruta | Pantalla | Binding |
|------|----------|---------|
| `Routes.QUARTER_EXTRACTS` | `QuarterExtractsPage` | `QuarterExtractsBinding` |

## Entrada UX

**Inventario → Otras acciones → Extractos** (`inventory_home_quick_actions.dart`).

## Permisos

| Tile | Condición |
|------|-----------|
| Acceso «Extractos» en inventario | `canAccessQuarterExtracts` (`access_quarter_extracts`) |
| Extracto de ventas / compras | Mismo permiso (hub completo) |

Ruta protegida con `quarterExtractsMiddleware` (`PermissionMiddleware`).

## Flujo

1. Usuario elige tipo (ventas / compras).
2. Selector de trimestre: **bottom sheet** (móvil / web estrecho) o **diálogo** (tablet / escritorio ancho) vía `PlatformLayout.usesWideLayout*`. Solo trimestres **cerrados** desde **T1 2026** (`kQuarterExtractEarliestPeriod`).
3. `CustomLoadingDialog` mientras Firestore + PDF + entrega.
4. Descarga web / share móvil con `deliverPdfBytes`.

## Consultas Firestore (solo lectura)

### Ventas

1. `SalesRepository.getSales(start, end)` — cabeceras del trimestre.
2. `SalesRepository.getSaleDetails(saleId)` × N — subcolección `details`.

### Compras

1. `PurchaseRepository.getPurchases(start, end)`.
2. `PurchaseRepository.getPurchaseDetails(purchaseId)` × N.

No se persiste PDF en Firestore ni Storage.

## Estructura PDF

### Ventas

- Resumen: total vendido, nº ventas y líneas de producto.
- Tabla detalle: fecha, producto, presentación, cantidad, precio unitario y subtotal por línea.

### Compras

- Resumen: total comprado, nº compras.
- **Detalle de compras:** fecha, **proveedor**, ítems y total por transacción.
- Tabla productos: nombre, presentación, cantidad, costo total.

## Archivos clave

- `lib/modules/quarter_extracts/`
- `lib/data/repositories/sales/sales_quarter_extract_repository.dart`
- `lib/data/repositories/purchase/purchase_quarter_extract_repository.dart`
- `lib/core/utils/periods/quarter_period_range_utils.dart`
- `lib/core/utils/pdf/sales_quarter_extract_pdf_builder.dart`
- `lib/core/utils/pdf/purchase_quarter_extract_pdf_builder.dart`

## Tests

- `test/quarter_period_range_utils_test.dart`
- `test/sales_quarter_extract_math_test.dart`
- `test/purchase_quarter_extract_math_test.dart`
- `test/sales_quarter_extract_pdf_test.dart`
- `test/purchase_quarter_extract_pdf_test.dart`
