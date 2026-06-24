---
name: Blue Chip Ledger — Cobra diarios (Web)
module: daily_lending
platform: web
frame: 1280x900
module_doc: docs/MODULE_DAILY_LENDING.md
dart_colors: lib/core/theme/app_design_colors.dart
dart_typography: lib/core/theme/app_deding_text_styles.dart
scaffold: lib/core/widgets/content/custom_scaffold.dart
# Tokens completos: docs/stitch_cash_shift/WEB/DESIGN.md
---

# Stitch — Cobra diarios (Web)

Tokens: [`docs/stitch_cash_shift/WEB/DESIGN.md`](../../stitch_cash_shift/WEB/DESIGN.md).

Prompts: [`../DEEPSEEK_DESIGN_BRIEF.md`](../DEEPSEEK_DESIGN_BRIEF.md).

Implementación: `DailyLendingBodyWeb`, `BorrowerLoansBodyWeb`, `CreateLoanBodyWeb`, `LoanDetailBodyWeb`.

**Regla navegación:** `CustomScaffold` — padding horizontal ~140px en web, **sin** NavigationRail en estas rutas.

---

## Layout web específico

| Pantalla | Layout |
|----------|--------|
| 01 Listado | Fila búsqueda + KPI; tabla ancho completo |
| 04 Nuevo préstamo | 2 columnas: formulario (~400px) \| resumen + tabla cuotas |
| 05 Detalle | 2 columnas: resumen sticky (~320px) \| tablas cuotas + abonos |
| 06 Abono | Modal centrado (~520px), no sheet |

---

## Checklist de pantallas

Imágenes sin ordenar: [`../_incoming/WEB/`](../_incoming/WEB/).

| # | Nombre pantalla | Título AppBar | Archivo PNG | Implementación Flutter | Hecho |
|---|-----------------|---------------|-------------|------------------------|-------|
| 01 | **Listado de deudores** | Cobra diarios | `01_listado_deudores.png` | `DailyLendingBodyWeb` | [x] |
| 02 | **Nuevo / editar deudor** | Nuevo deudor / Editar deudor | `02_dialog_nuevo_deudor.png` | `LoanBorrowerFormDialog` | [x] |
| 03 | **Préstamos del deudor** | {nombre deudor} | `03_prestamos_deudor.png` | `BorrowerLoansBodyWeb` | [x] |
| 04 | **Nuevo préstamo** | Nuevo préstamo | `04_nuevo_prestamo.png` | `CreateLoanBodyWeb` | [x] |
| 05 | **Detalle del préstamo** | Detalle del préstamo | `05_detalle_prestamo.png` | `LoanDetailBodyWeb` | [x] |
| 06 | **Registrar abono** | Registrar abono | `06_modal_registrar_abono.png` | `RegisterLoanPaymentSheet` (modal web) | [x] |
| 07 | **Permisos de ayudantes** | Ayudantes | `07_ayudantes_permisos.png` | `AssistantsManagementPage` | [x] |

> Versión **mobile** de cada pantalla (mismo #, distinto layout): [`../MOBILE/DESIGN.md`](../MOBILE/DESIGN.md).
