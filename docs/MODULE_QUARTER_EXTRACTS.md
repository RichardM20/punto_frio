# Módulo Extractos trimestrales

**Última actualización:** julio 2026 (v2.8.1+37).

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
3. `CustomLoadingDialog` mientras Firestore + PDF + entrega (`runPdfGenerationOffUi` en nativo; cede frame en web).
4. Descarga web / share móvil con `deliverPdfBytes`.

## Consultas Firestore (solo lectura)

### Ventas

1. `SalesRepository.getSales(start, end)` — cabeceras del trimestre.

### Compras

1. `PurchaseRepository.getPurchases(start, end)` — cabeceras del trimestre.

No se consultan subcolecciones `details` (evita N+1 y bloqueos con alto volumen).

No se persiste PDF en Firestore ni Storage.

## Estructura PDF

### Ventas

- Resumen: total vendido y nº ventas.
- **Detalle de ventas:** fecha, descripción, ítems y total por transacción.

### Compras

- Resumen: total comprado y nº compras.
- **Detalle de compras:** fecha, proveedor, productos (descripción), ítems y total por transacción.

## Archivos clave

- `lib/modules/quarter_extracts/`
- `lib/data/repositories/sales/sales_quarter_extract_repository.dart`
- `lib/data/repositories/purchase/purchase_quarter_extract_repository.dart`
- `lib/core/utils/periods/quarter_period_range_utils.dart`
- `lib/core/utils/pdf/pdf_multi_page_limits.dart`
- `lib/core/utils/pdf/run_pdf_generation_off_ui.dart`
- `lib/core/utils/pdf/sales_quarter_extract_pdf_builder.dart`
- `lib/core/utils/pdf/purchase_quarter_extract_pdf_builder.dart`

## Tests

- `test/quarter_period_range_utils_test.dart`
- `test/sales_quarter_extract_math_test.dart`
- `test/purchase_quarter_extract_math_test.dart`
- `test/sales_quarter_extract_pdf_test.dart`
- `test/purchase_quarter_extract_pdf_test.dart`
