---
name: Blue Chip Ledger — Cobra diarios (Mobile)
module: daily_lending
platform: mobile
frame: 360x800
module_doc: docs/MODULE_DAILY_LENDING.md
dart_colors: lib/core/theme/app_design_colors.dart
dart_typography: lib/core/theme/app_deding_text_styles.dart
scaffold: lib/core/widgets/content/custom_scaffold.dart
# Tokens completos: copiar bloque colors/typography de docs/stitch_cash_shift/MOBILE/DESIGN.md
---

# Stitch — Cobra diarios (Mobile)

Tokens de color y tipografía: **mismos que** [`docs/stitch_cash_shift/MOBILE/DESIGN.md`](../../stitch_cash_shift/MOBILE/DESIGN.md) (Blue Chip Ledger).

Prompts Stitch / DeepSeek: [`../DEEPSEEK_DESIGN_BRIEF.md`](../DEEPSEEK_DESIGN_BRIEF.md).

Implementación: [`lib/modules/daily_lending/`](../../../lib/modules/daily_lending/) — `DailyLendingBodyMobile`, `BorrowerLoansBodyMobile`, etc.

**Regla navegación:** `CustomScaffold` con AppBar + back. **Sin** bottom navigation bar.

---

## Uso de tokens en este módulo

| UI | Color | Texto |
|----|-------|-------|
| AppBar | `primary` / `onPrimary` | `appBarTitle` |
| KPI «Total por cobrar» | `primary` o `onSuccess` en monto | `boldInter20` / `extraBoldManrope28` |
| Card deudor / préstamo | `surface` + borde `divider` | nombre `semiboldInter14`, monto `boldInter14(primary)` |
| Saldo activo | `primary` | `boldInter16(primary)` |
| Botón WhatsApp / Maps | outlined `primary` | `semiboldInter13` |
| Segmented Fijo/Variable | `primary` seleccionado | Inter 14px |
| Sheet abono handle | `outlineVariant` | título `semiboldInter20` |
| Estado Pagado | `successSurface` / `onSuccess` | badge `semiboldInter11` |

---

## Checklist de pantallas

Imágenes sin ordenar: [`../_incoming/MOBILE/`](../_incoming/MOBILE/).

| # | Nombre pantalla | Título AppBar | Archivo PNG | Implementación Flutter | Hecho |
|---|-----------------|---------------|-------------|------------------------|-------|
| 01 | **Listado de deudores** | Cobra diarios | `01_listado_deudores.png` | `DailyLendingPage` / `DailyLendingBodyMobile` | [ ] |
| 02 | **Nuevo / editar deudor** | Nuevo deudor / Editar deudor | `02_dialog_nuevo_deudor.png` | `LoanBorrowerFormDialog` | [ ] |
| 03 | **Préstamos del deudor** | {nombre deudor} | `03_prestamos_deudor.png` | `BorrowerLoansPage` / `BorrowerLoansBodyMobile` | [ ] |
| 04 | **Nuevo préstamo** | Nuevo préstamo | `04_nuevo_prestamo.png` | `CreateLoanPage` / `CreateLoanBodyMobile` | [ ] |
| 05 | **Detalle del préstamo** (activo) | Detalle del préstamo | `05_detalle_prestamo_activo.png` | `LoanDetailPage` / `LoanDetailBodyMobile` | [ ] |
| 05b | **Detalle del préstamo** (pagado) | Detalle del préstamo | `05b_detalle_prestamo_pagado.png` | mismo, estado `paid` | [ ] |
| 06 | **Registrar abono** | Registrar abono | `06_sheet_registrar_abono.png` | `RegisterLoanPaymentSheet` (bottom sheet) | [ ] |
| 07 | **Permisos de ayudantes** | Ayudantes | `07_ayudantes_permisos.png` | `AssistantPermissionsSection` | [ ] |

> Versión **web** de cada pantalla (mismo #, distinto layout): [`../WEB/DESIGN.md`](../WEB/DESIGN.md).

---

## Patrones de componente

| Patrón | Widget Flutter |
|--------|----------------|
| Pantalla módulo | `CustomScaffold` + `bodyMobile` |
| Diálogo deudor | `CustomAlertDialog` |
| Abono | `RoundedDraggableSheetShell` + `PaymentMethodAccountSelector` |
| Tabla preview cuotas | `LoanSchedulePreviewTable` |
| FAB | `FloatingActionButton.extended` en `CustomScaffold` |
