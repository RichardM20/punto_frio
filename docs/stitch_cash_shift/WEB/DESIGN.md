---
name: Blue Chip Ledger — Cierre de caja (Web)
module: cash_shift
platform: web
frame: 1280x900
content-max-width: 960px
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
  # —— Modal wizard (layout web, no está en Dart) ——
  modal-overlay: 'rgba(0,0,0,0.4)'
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
  modal: 16px
  button: 10px
spacing:
  sm: 8px
  md: 16px
  lg: 24px
  container-padding: 24px
modal:
  paso1-width: 640px
  paso2-width: 720px
  paso3-width: 640px
  max-height: 85vh
---

# Stitch — Cierre de caja (Web)

Tokens sincronizados con [`lib/core/theme/app_design_colors.dart`](../../../lib/core/theme/app_design_colors.dart) y [`lib/core/theme/app_deding_text_styles.dart`](../../../lib/core/theme/app_deding_text_styles.dart).

Referencia de implementación: [`.cursor/plans/cierre_caja_diario_aa455f07.plan.md`](../../../.cursor/plans/cierre_caja_diario_aa455f07.plan.md).

Contraparte mobile: [`docs/stitch_cash_shift/MOBILE/DESIGN.md`](../MOBILE/DESIGN.md).

---

## Uso de tokens en este módulo

| UI | Color (`AppDesignColors`) | Texto (`AppDesignTextStyles`) |
|----|---------------------------|-------------------------------|
| Fondo página | `background` | — |
| Modal wizard | `surface` | título `semiboldInter20()` |
| Modal overlay | `modal-overlay` (layout) | — |
| Tabla header | `surfaceContainerLow` | `semiboldInter12(onSurfaceStrong)` |
| Celdas tabla | `surface` | `regularInter14()` / montos `boldInter14()` |
| Total esperado modal | `primaryExtraLight` | `extraBoldManrope26()` |
| Banner recordatorio web | `warningSurface` | `semiboldInter14(onWarning)` |
| Footer modal borde | `divider` | botones `semiboldInter14` |

_(Resto de mapeos igual que mobile; ver MOBILE `DESIGN.md`.)_

---

## Cómo exportar desde Stitch

1. Frame **1280 × 900 px** por pantalla.
2. Contenido principal centrado, **max-width 960px** (salvo modales).
3. Exportar PNG con nombre de la tabla → guardar en **esta carpeta**.
4. HTML opcional: `NN_nombre.code.html`.
5. Revisión en Cursor: *«Revisa `docs/stitch_cash_shift/WEB/`»*.

Imágenes sin ordenar: [`docs/stitch_cash_shift/_incoming/WEB/`](../_incoming/WEB/).

---

## Web vs mobile (diferencias clave)

| Flujo | Mobile | Web |
|-------|--------|-----|
| Apertura / éxito cierre | Bottom sheet | Modal centrado o sheet (preferir **modal** en wizard) |
| Wizard cierre pasos 1–3 | Bottom sheet 80% alto | **Modal centrado** + overlay, tablas horizontales |
| Panel cuentas | Chips scroll horizontal | `Wrap` / grid 2–3 columnas |
| Páginas 04–07, 12 | `CustomScaffold` + AppBar + `bodyMobile` (**sin bottom nav**) | **`CustomScaffold`** sin AppBar + `bodyWeb` (**sin NavigationRail**) |
| Navegación home | Bottom bar 4 tabs (solo `HomePage`) | NavigationRail (solo `HomePage`) |
| Recordatorio | Switch + time picker | Igual + **banner** in-app (sin push) |

**Prohibido:** sidebar nuevo (Tablero, Reportes fiscales, Config POS) que no exista en la app.

---

## Modal wizard (pasos 8–10) — spec

```
Overlay: modal-overlay rgba(0,0,0,0.4)
Card: surface #ffffff, radius 16px, shadow 0 8px 32px rgba(0,0,0,0.12)

Paso 1: ancho 640px — tabla resumen por cuenta
Paso 2: ancho 720px — tabla Esperado | Contado | Diferencia
Paso 3: ancho 640px — resumen 2 columnas + checkbox

Header: [X] + «Cerrar caja» semiboldInter20 + «Paso N de 3» regularInter13 + stepper
Footer: borde-top divider — Volver | Primary primary
```

Fondo detrás del modal: home difuminado (panel cuentas `primaryExtraLight` visible).

---

## Checklist de pantallas (Web)

| # | Archivo PNG | Pantalla | Patrón UI | Estado |
|---|-------------|----------|-----------|--------|
| 01 | — | Panel cuentas | `FinancialAccountsSection` (código existente) | [✓] código |
| 02 | `02_dialog_nueva_cuenta.png` | Modal nueva cuenta | Extender `CreateAccountDialogContent` | [x] ✓ |
| 03 | `03_dialog_editar_cuenta.png` | Modal editar cuenta | Modal centrado | [x] |
| 04 | `04_cash_shift_sin_caja_mayor.png` | Empty state | Página centrada | [x] |
| 05 | `05_cash_shift_caja_cerrada.png` | Caja cerrada + historial (2 cols) | Página | [x] |
| 06 | `06_modal_abrir_caja.png` | Apertura turno | Modal ~520px | [x] |
| 07 | `07_cash_shift_turno_abierto.png` | Turno abierto (2 cols) | Página | [x] |
| 08 | `08_modal_cierre_paso1_resumen.png` | Wizard paso 1/3 — tabla resumen | Modal 640px | [x] |
| 09 | `09_modal_cierre_paso2_arqueo.png` | Wizard paso 2/3 — arqueo | Modal 720px | [x] |
| 10 | `10_modal_cierre_paso3_confirmar.png` | Wizard paso 3/3 | Modal 640px | [x] |
| 11 | `11_modal_turno_cerrado.png` | Éxito + PDF | Modal ~480px | [x] |
| 12 | `12_reporte_z_preview.png` | Preview Reporte Z | Modal 720px o página | [x] |
| 13 | — | Bloqueo ventas | `CustomAlertDialog` / snackbar (sin Stitch) | [✓] código |
| 14 | — | Recordatorio cierre | Banner custom en `InventoryPage` (sin Stitch) | [✓] código |

---

## Layout web — `CashShiftPage` turno abierto

**Sin NavigationRail ni barra inferior** — pantalla de ruta independiente (`Get.toNamed`), igual que otras páginas de detalle del repo.

Implementar con [`CustomScaffold`](../../../lib/core/widgets/content/custom_scaffold.dart): **sin AppBar** en web; título «Cierre de caja» + control volver en `bodyWeb`. **No** pasar `bottomNavigationBar`.

```
┌────────────────────────────────────────────────────────────────┐
│  ← Cierre de caja  (título + back en bodyWeb)                 │
│  ┌─────────────────────┬──────────────────────┐                 │
│  │ Banner turno abierto│ Recordatorio         │                 │
│  │ Card caja mayor     │ Historial turnos     │                 │
│  │ Ventas/Gastos/Neto  │                      │                 │
│  │ [Cerrar caja]       │                      │                 │
│  └─────────────────────┴──────────────────────┘                 │
└────────────────────────────────────────────────────────────────┘
```

El **NavigationRail** y el **bottom nav** solo existen en [`HomePage`](../../../lib/modules/home/pages/home_page.dart). Los PNG Stitch 04–07 que dibujan rail son guía visual — **omitir** esos controles en Flutter.

---

## Restricciones (igual que mobile)

- Colores y textos **solo** de `AppDesignColors` / `AppDesignTextStyles`.
- Sin KPI «+X % vs ayer» en caja mayor.
- Arqueo: preferir cuentas **efectivo**; banco solo si está en apertura.
- Implementación Flutter: **`CustomScaffold`** para páginas 04–07 y 12; modales wizard con `LayoutService.dialogMaxW`.

---

## Notas de revisión IA

```
Fecha: 2026-06-16
Pantallas Stitch: 10/12 útiles (01, 13, 14 por código; 02 pendiente PNG)
01: FinancialAccountsSection — sin mockup
02: 02_dialog_nueva_cuenta.png — aprobado
14: banner en InventoryPage bajo FinancialAccountsSection
Aprobado para implementar: sí (módulo caja)
```
