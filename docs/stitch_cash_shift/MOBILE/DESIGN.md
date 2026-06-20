---
name: Blue Chip Ledger — Cierre de caja (Mobile)
module: cash_shift
platform: mobile
frame: 360x800
plan: .cursor/plans/cierre_caja_diario_aa455f07.plan.md
dart_colors: lib/core/theme/app_design_colors.dart
dart_typography: lib/core/theme/app_deding_text_styles.dart
colors:
  # —— Marca primaria (AppDesignColors) ——
  primary: '#153998'
  primary-light: '#c8dbff'
  primary-extra-light: '#ecf2ff'
  primary-dark: '#00174c'
  primary-surface: '#dbe1ff'
  on-primary: '#ffffff'
  # —— Marca secundaria ——
  secondary: '#536dfe'
  on-secondary: '#ffffff'
  # —— Superficies y fondo ——
  on-surface: '#191c1e'
  on-surface-strong: '#424242'
  on-surface-variant: '#757575'
  on-surface-muted: '#616161'
  on-surface-variant-light: '#bdbdbd'
  hint: '#9e9e9e'
  background: '#f8f9fc'
  surface: '#ffffff'
  outline-variant: '#c4c5d4'
  outline: '#747684'
  surface-container-low: '#f2f3f6'
  # —— Neutrales / bordes ——
  border-subtle: '#f1f5f9'
  border-chip: '#1f000000'
  divider: '#e0e0e0'
  divider-alpha35: '#59e0e0e0'
  # —— Semánticos ——
  success: '#1a8754'
  success-surface: '#e8f5e9'
  success-border: '#c8e6c9'
  success-border-strong: '#a5d6a7'
  on-success: '#2e7d32'
  on-success-strong: '#1b5e20'
  success-snackbar: 'rgba(76, 175, 80, 0.8)'
  error: '#e53935'
  on-error: '#ffffff'
  error-surface: '#ffebee'
  error-snackbar: 'rgba(255, 82, 82, 0.9)'
  warning: '#f57c00'
  on-warning: '#ef6c00'
  warning-surface: '#fff3e0'
  info-snackbar: '#546e7a'
  # —— Variación producto frío / clima ——
  variation-cold-icon: '#153998'
  variation-cold-surface: '#e8eef9'
  variation-cold-border: '#b8c9e8'
  variation-ambient-icon: '#e65100'
  variation-ambient-surface: '#fff0e5'
  variation-ambient-border: '#ffe0b2'
typography:
  # Inter Regular (w400) — default color onSurfaceVariant (#757575)
  regular-inter-9:
    dart: regularInter9
    fontFamily: Inter
    fontSize: 9px
    fontWeight: '400'
  regular-inter-10:
    dart: regularInter10
    fontFamily: Inter
    fontSize: 10px
    fontWeight: '400'
  regular-inter-11:
    dart: regularInter11
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '400'
  regular-inter-12:
    dart: regularInter12
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
  regular-inter-13:
    dart: regularInter13
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
  regular-inter-14:
    dart: regularInter14
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
  regular-inter-16:
    dart: regularInter16
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
  # Inter Semibold (w600)
  semibold-inter-11:
    dart: semiboldInter11
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '600'
    defaultColor: '#757575'
  semibold-inter-12:
    dart: semiboldInter12
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    defaultColor: '#153998'
  semibold-inter-13:
    dart: semiboldInter13
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '600'
    defaultColor: '#757575'
  semibold-inter-14:
    dart: semiboldInter14
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    defaultColor: '#191c1e'
  semibold-inter-15:
    dart: semiboldInter15
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '600'
    defaultColor: '#191c1e'
  semibold-inter-16:
    dart: semiboldInter16
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    defaultColor: '#757575'
  semibold-inter-18:
    dart: semiboldInter18
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    defaultColor: '#191c1e'
  semibold-inter-20:
    dart: semiboldInter20
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '600'
    defaultColor: '#191c1e'
  # Inter Bold (w700)
  bold-inter-12:
    dart: boldInter12
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '700'
    defaultColor: '#191c1e'
  bold-inter-13:
    dart: boldInter13
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '700'
    defaultColor: '#191c1e'
  bold-inter-14:
    dart: boldInter14
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '700'
    lineHeight: 1.2
    defaultColor: '#191c1e'
  bold-inter-16:
    dart: boldInter16
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '700'
    lineHeight: 1.2
    defaultColor: '#191c1e'
  bold-inter-18:
    dart: boldInter18
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '700'
    defaultColor: '#191c1e'
  bold-inter-20:
    dart: boldInter20
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '700'
    defaultColor: '#ffffff'
  app-bar-title:
    dart: appBarTitle
    alias: bold-inter-20
    note: Título AppBar sobre fondo primary; default onPrimary
  # Inter ExtraBold (w800)
  extra-bold-inter-14:
    dart: extraBoldInter14
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '800'
    defaultColor: '#153998'
  extra-bold-inter-16:
    dart: extraBoldInter16
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '800'
    defaultColor: '#191c1e'
  extra-bold-inter-18:
    dart: extraBoldInter18
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '800'
    defaultColor: '#191c1e'
  extra-bold-inter-26:
    dart: extraBoldInter26
    fontFamily: Inter
    fontSize: 26px
    fontWeight: '800'
    defaultColor: '#191c1e'
  # Manrope Display / KPI
  bold-manrope-18:
    dart: boldManrope18
    fontFamily: Manrope
    fontSize: 18px
    fontWeight: '700'
    defaultColor: '#191c1e'
  extra-bold-manrope-26:
    dart: extraBoldManrope26
    fontFamily: Manrope
    fontSize: 26px
    fontWeight: '800'
    defaultColor: '#191c1e'
  extra-bold-manrope-28:
    dart: extraBoldManrope28
    fontFamily: Manrope
    fontSize: 28px
    fontWeight: '800'
    defaultColor: '#191c1e'
  extra-bold-manrope-32:
    dart: extraBoldManrope32
    fontFamily: Manrope
    fontSize: 32px
    fontWeight: '800'
    defaultColor: '#191c1e'
rounded:
  input: 10px
  card: 12px
  chip: 8px
  sheet-top: 22px
  sheet-bottom: 16px
  button: 10px
spacing:
  base: 4px
  sm: 8px
  md: 16px
  lg: 24px
  container-padding: 16px
---

# Stitch — Cierre de caja (Mobile)

Tokens sincronizados con [`lib/core/theme/app_design_colors.dart`](../../../lib/core/theme/app_design_colors.dart) y [`lib/core/theme/app_deding_text_styles.dart`](../../../lib/core/theme/app_deding_text_styles.dart).

Referencia de implementación: [`.cursor/plans/cierre_caja_diario_aa455f07.plan.md`](../../../.cursor/plans/cierre_caja_diario_aa455f07.plan.md).

Contraparte web: [`docs/stitch_cash_shift/WEB/DESIGN.md`](../WEB/DESIGN.md).

---

## Uso de tokens en este módulo

| UI | Color (`AppDesignColors`) | Texto (`AppDesignTextStyles`) |
|----|---------------------------|-------------------------------|
| Panel cuentas fondo | `primaryExtraLight` | `boldInter16(primaryDark)` título sección |
| Total en cuentas | `primaryDark` | `semiboldInter14(primaryDark)` |
| Saldo en AccountChip | `onSuccess` | `boldInter14(onSuccess)` |
| Tipo cuenta en chip | `onSurfaceVariant` | `regularInter11(onSurfaceVariant)` |
| Título sheet | `onSurface` | `semiboldInter20()` |
| Saldo display turno | `onSurface` | `extraBoldManrope28()` |
| Banner turno abierto | `successSurface` | `semiboldInter14(onSuccess)` |
| Badge Caja mayor | `primaryExtraLight` / `primaryDark` | `semiboldInter11(primaryDark)` |
| Info card | `primaryExtraLight` | `regularInter13(primaryDark)` |
| Handle sheet | `outlineVariant` | — |
| Variance Cuadra | `successSurface` / `onSuccess` | `semiboldInter12(onSuccess)` |
| Variance Faltante | `errorSurface` / `error` | `semiboldInter12(error)` |
| Variance Sobrante | `warningSurface` / `onWarning` | `semiboldInter12(onWarning)` |
| AppBar Cierre de caja | `primary` fondo | `appBarTitle()` → `boldInter20(onPrimary)` |
| Bottom nav | `primary` fondo | ítems `onPrimary` / `onSurfaceVariantLight` |

---

## Cómo exportar desde Stitch

1. Frame **360 × 800 px** por pantalla.
2. Exportar **PNG** con el nombre de la tabla de abajo → guardar en **esta carpeta**.
3. Si Stitch exporta **HTML/código**, guardar como `NN_nombre.code.html` (opcional).
4. Marcar el checklist (`[x]`) cuando el PNG esté en el repo.
6. Revisión en Cursor: *«Revisa `docs/stitch_cash_shift/MOBILE/`»* o adjunta capturas en el chat.

Imágenes sin ordenar: colócalas primero en [`docs/stitch_cash_shift/_incoming/MOBILE/`](../_incoming/MOBILE/) y pide renombrar en el chat.

**No commitear** URLs privadas de Stitch con tokens; solo assets locales.

---

## Restricciones de diseño (obligatorio)

| Hacer | No hacer |
|-------|----------|
| Colores solo de `AppDesignColors` (YAML arriba) | Amarillo/dorado en CTAs principales |
| Textos con tokens `AppDesignTextStyles` | `TextStyle(...)` ad-hoc en mockups |
| Bottom nav: Inventario · Productos · Ventas · Compras | Tabs inventados (Caja / Historial / Ajustes) |
| Páginas 04–07, 12: **`CustomScaffold`** (`bodyMobile`), **sin bottom nav** | `Scaffold` + `AppBar` ad-hoc; navbar/rail en `CashShiftPage`; tab del home |
| Panel cuentas = extensión compacta del home | Dashboard nuevo con movimientos / % vs ayer |
| Sheets: `RoundedDraggableSheetShell` (handle 22px) | Sidebar web en frames mobile |
| Montos COP: `$ 1.234.567` | Decimales o USD |

---

## Checklist de pantallas (Mobile)

Copia cada PNG en esta carpeta. Estado: `[ ]` pendiente · `[x]` exportado · `[~]` revisado por IA · `[✓]` aprobado para Flutter.

| # | Archivo PNG | Pantalla | Patrón UI | Estado |
|---|-------------|----------|-----------|--------|
| 01 | — | Panel cuentas | `FinancialAccountsSection` (código existente) | [✓] código |
| 02 | `02_dialog_nueva_cuenta.png` | Modal nueva cuenta + switch caja mayor | Extender `CreateAccountDialogContent` | [x] ✓ |
| 03 | `03_dialog_editar_cuenta.png` | Modal editar cuenta | `CustomAlertDialog` | [x] |
| 04 | `04_cash_shift_sin_caja_mayor.png` | `CashShiftPage` empty state | Página + CTA | [x] |
| 05 | `05_cash_shift_caja_cerrada.png` | `CashShiftPage` sin turno abierto + historial | Página | [x] |
| 06 | `06_sheet_abrir_caja.png` | Sheet apertura turno (saldos efectivo) | Bottom sheet ~70% | [x] |
| 07 | `07_cash_shift_turno_abierto.png` | `CashShiftPage` turno abierto + recordatorio | Página | [x] |
| 08 | `08_sheet_cierre_paso1_resumen.png` | Wizard cierre paso 1/3 resumen movimientos | Bottom sheet ~80% | [x] |
| 09 | `09_sheet_cierre_paso2_arqueo.png` | Wizard paso 2/3 arqueo + notas | Bottom sheet | [x] |
| 10 | `10_sheet_cierre_paso3_confirmar.png` | Wizard paso 3/3 confirmación | Bottom sheet | [x] |
| 11 | `11_sheet_turno_cerrado.png` | Éxito post-cierre + Compartir PDF | Bottom sheet / modal | [x] |
| 12 | `12_reporte_z_preview.png` | Vista preview Reporte Z (scroll) | Página o sheet alto | [x] |
| 13 | — | Bloqueo ventas sin turno | `CustomSnackbar` + redirect (sin Stitch) | [✓] código |
| 14 | — | Recordatorio cierre | Banner en `InventoryPage` + notificación móvil | [✓] código |

---

## Brand & style (mobile)

Corporate Modern, minimalismo funcional. Prioridad: **montos COP legibles** y flujo de cierre en 3 pasos sin fricción.

- **Sheets:** handle `outlineVariant`, título `semiboldInter20()`, body scroll, footer `PrimaryButton` `primary`.
- **AccountChip:** card `surface` ~190×120, saldo `boldInter14(onSuccess)`.
- **VarianceBadge:** Cuadra (`successSurface`/`onSuccess`) · Sobrante (`warningSurface`/`onWarning`) · Faltante (`errorSurface`/`error`).
- **Info cards:** fondo `primaryExtraLight`, icono info `primary`, texto `regularInter13(primaryDark)`.

---

## Navegación (no cambiar)

El **home** mantiene barra inferior `primary`: **Inventario | Productos | Ventas | Compras**.

**`CashShiftPage` NO lleva navbar ni rail.** Es ruta aparte (`Get.toNamed`), pantalla completa. El usuario sale con **back** (AppBar en móvil). Los mockups Stitch que muestran bottom nav o rail en frames 04–07 son **referencia de marca** — **no** implementar esos controles en esta pantalla.

**Shell:** [`CustomScaffold`](../../../lib/core/widgets/content/custom_scaffold.dart) sin `bottomNavigationBar` — móvil: AppBar «Cierre de caja» + back; cuerpo en `bodyMobile`. Sheets (06, 08–11) fuera del scaffold.

---

## Notas de revisión IA

_Espacio para anotar feedback tras cada ronda Stitch:_

```
Fecha: 2026-06-16
Pantallas Stitch: 10/11 útiles (01 y 13 por código; 02 pendiente PNG válido)
01: extender FinancialAccountsSection — sin mockup Stitch
02: 02_dialog_nueva_cuenta.png — aprobado (mobile + web)
13: modal/snackbar en ventas — sin mockup
Desviaciones Stitch: bottom nav inventado; ignorar en Flutter
Aprobado para implementar: sí (módulo caja); 02 cuando llegue PNG
```
