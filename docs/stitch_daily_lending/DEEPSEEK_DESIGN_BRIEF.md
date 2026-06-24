# Brief de diseño — Módulo Cobra diarios (Stitch / DeepSeek)

Documento para **Google Stitch**, **DeepSeek** u otra IA de UI: generar pantallas alineadas con el design system del repo.

**Cómo usar**

1. Adjunta este archivo como contexto.
2. Por pantalla: copia el bloque **§1 Global** + el `prompt_deepseek` de la pantalla.
3. Si refinás: adjunta el PNG de referencia en `MOBILE/` o `WEB/`.
4. Exportá con el `output_filename` indicado.
5. Soltá en `docs/stitch_daily_lending/_incoming/` y pedí ordenar en Cursor.

**Implementación Flutter:** colores → `lib/core/theme/app_design_colors.dart`; textos → `lib/core/theme/app_deding_text_styles.dart`; shell → `lib/core/widgets/content/custom_scaffold.dart`. Módulo → `lib/modules/daily_lending/`. Producto → `docs/MODULE_DAILY_LENDING.md`.

---

## Mobile y web: diseños separados (obligatorio)

Este módulo **no** usa un solo mockup responsive. Hay que exportar **dos conjuntos independientes** de PNG:

| Plataforma | Marco Stitch | Carpeta destino | Prompts en este doc |
|------------|--------------|-----------------|---------------------|
| **Mobile** | **360 × 800** px | `docs/stitch_daily_lending/MOBILE/` | `MOBILE-01` … `MOBILE-07` |
| **Web** | **1280 × 900** px | `docs/stitch_daily_lending/WEB/` | `WEB-01` … `WEB-07` |

**Reglas:**

- Cada pantalla funcional se diseña **dos veces**: una versión móvil y una versión web (mismo flujo, layout distinto).
- **No** reutilizar el PNG mobile escalado como referencia web (ni al revés).
- Mismo **nombre de pantalla** y datos de ejemplo en ambas; cambian patrones de UI (lista vs tabla, FAB vs botón header, sheet vs modal, 1 columna vs 2 columnas).
- Al exportar, soltar en `_incoming/MOBILE/` o `_incoming/WEB/` según corresponda.

Checklists por plataforma: [`MOBILE/DESIGN.md`](MOBILE/DESIGN.md) · [`WEB/DESIGN.md`](WEB/DESIGN.md).

---

## Catálogo de pantallas (nombre, archivo, Flutter)

Título que ve el usuario en **AppBar / encabezado** entre comillas. Archivos PNG con el **mismo prefijo numérico** en `MOBILE/` y `WEB/` salvo donde se indica variante.

| # | Nombre de pantalla | Título UI | Archivo PNG (mobile) | Archivo PNG (web) | Página Flutter | Body Flutter |
|---|-------------------|-----------|----------------------|-------------------|----------------|--------------|
| **01** | **Listado de deudores** | «Cobra diarios» | `01_listado_deudores.png` | `01_listado_deudores.png` | `DailyLendingPage` | `DailyLendingBodyMobile` / `DailyLendingBodyWeb` |
| **02** | **Nuevo / editar deudor** | «Nuevo deudor» / «Editar deudor» | `02_dialog_nuevo_deudor.png` | `02_dialog_nuevo_deudor.png` | — (diálogo) | `LoanBorrowerFormDialog` |
| **03** | **Préstamos del deudor** | «Carlos Mendoza» (nombre del deudor) | `03_prestamos_deudor.png` | `03_prestamos_deudor.png` | `BorrowerLoansPage` | `BorrowerLoansBodyMobile` / `BorrowerLoansBodyWeb` |
| **04** | **Nuevo préstamo** | «Nuevo préstamo» | `04_nuevo_prestamo.png` | `04_nuevo_prestamo.png` | `CreateLoanPage` | `CreateLoanBodyMobile` / `CreateLoanBodyWeb` |
| **05** | **Detalle del préstamo** | «Detalle del préstamo» | `05_detalle_prestamo_activo.png` | `05_detalle_prestamo.png` | `LoanDetailPage` | `LoanDetailBodyMobile` / `LoanDetailBodyWeb` |
| **05b** | **Detalle préstamo pagado** *(solo mobile, opcional)* | «Detalle del préstamo» | `05b_detalle_prestamo_pagado.png` | — | `LoanDetailPage` | mismo, estado liquidado |
| **06** | **Registrar abono** | «Registrar abono» | `06_sheet_registrar_abono.png` *(bottom sheet)* | `06_modal_registrar_abono.png` *(modal centrado)* | — (overlay) | `RegisterLoanPaymentSheet` |
| **07** | **Permisos de ayudantes** *(opcional)* | «Ayudantes» | `07_ayudantes_permisos.png` | `07_ayudantes_permisos.png` | `AssistantsManagementPage` | `AssistantPermissionsSection` |

**Diferencias mobile vs web por pantalla:**

| # | Mobile | Web |
|---|--------|-----|
| 01 | Lista de cards + FAB «Nuevo deudor» | Tabla ancha + botón «+ Nuevo deudor» en header |
| 02 | `CustomAlertDialog` centrado | Modal centrado ~480px |
| 03 | Cards préstamo + FAB «Nuevo préstamo» | Tabla préstamos + botón header |
| 04 | Formulario scroll 1 columna | 2 columnas: formulario \| resumen + cuotas |
| 05 | Scroll 1 columna | 2 columnas: resumen sticky \| tablas |
| 06 | `RoundedDraggableSheetShell` | Modal ~520px (no bottom sheet) |
| 07 | Tarjeta ayudante expandida | Tarjeta ancha + grid de switches |

---

## 1. Bloque global (pegar al inicio de CADA prompt)

```
App: POS inventario de bebidas, Colombia. Módulo: Cobra diarios (préstamos con interés en efectivo; NO confundir con fiados de productos).

Estilo: Corporate Modern, minimalismo funcional, montos COP muy legibles. Sistema: Blue Chip Ledger.

Colores obligatorios (AppDesignColors):
- primary #153998, on-primary #FFFFFF
- primary-extra-light #ECF2FF, primary-dark #00174C
- background #F8F9FC, surface #FFFFFF, surface-container-low #F2F3F6
- on-surface #191C1E, on-surface-variant #757575, on-surface-muted #616161
- outline-variant #C4C5D4, divider #E0E0E0
- success / on-success #1A8754 / #2E7D32 (estado Pagado, montos positivos)
- error #E53935 (solo si hay error o faltante)

Tipografía:
- Inter: cuerpo, labels, AppBar, tablas
- Manrope ExtraBold 26–28px: KPI y totales grandes
- Montos COP: $ 1.234.567 (sin decimales, separador miles con punto)

Navegación CRÍTICA:
- Pantallas del módulo usan CustomScaffold: AppBar con flecha atrás + título.
- NO incluir bottom navigation bar ni NavigationRail (rutas internas, no Home).
- Entrada del usuario: Inventario → acción rápida «Cobra diarios».

Componentes:
- Inputs: fondo #F2F3F6, radius 10px, label Inter 12–13px #757575
- Cards: blanco, borde #E0E0E0, radius 12px
- Botón primario: relleno #153998, texto blanco, radius 10px
- Botón outlined: borde y texto #153998
- FAB extended: primary, icono + texto («Nuevo deudor», «Nuevo préstamo»)
- Bottom sheet: handle 4×40px #C4C5D4, top radius 22px
- Modal web: overlay rgba(0,0,0,0.4), card radius 16px

Datos de ejemplo (usar en todas las pantallas):
- Negocio: Punto Frío
- Deudor A: Carlos Mendoza | 310 555 1234 | Cra 15 # 45-20, Bogotá
- Deudor B: María López | 300 111 8899 | Calle 80 # 12-30
- Deudor C: Jorge Pérez | 315 222 3344 | Av 68 # 25-10
- KPI total por cobrar: $ 2.450.000
- Préstamo activo: capital $ 500.000, 10% interés, Fijo, 3 cuotas, pendiente $ 385.000
- Préstamo pagado: capital $ 200.000, estado Pagado, pendiente $ 0
- Cuenta desembolso: Caja Principal · saldo $ 800.000
- Abono ejemplo: $ 150.000 vía Caja Principal, 20 oct · 09:15 a. m.
```

---

## 2. Contexto del producto

| Tema | Detalle |
|------|---------|
| **Dueño** | Ve todos los deudores del negocio; gestiona permisos de ayudantes |
| **Ayudante** | Solo ve/gestiona sus propios deudores (`access_daily_lending`) |
| **Interés fijo** | Total = capital + capital × % × meses |
| **Interés variable** | Plan estimado; devengo diario sobre saldo |
| **Desembolso** | Obligatorio desde cuenta financiera al crear préstamo |
| **Integraciones** | WhatsApp (`wa.me`), Google Maps (geo o dirección), PDF estado de cuenta |

Detalle de pantallas, nombres y archivos: ver **§ Catálogo de pantallas** arriba.

---

## 3. Inventario de referencias PNG

Estado de exportación. Cada fila = **un PNG por plataforma** (mobile y web por separado).

### MOBILE — `docs/stitch_daily_lending/MOBILE/` (360×800)

| ID | Nombre pantalla | Archivo | Prompt | Estado |
|----|-----------------|---------|--------|--------|
| MOBILE-01 | Listado de deudores | `01_listado_deudores.png` | §4 MOBILE-01 | exportado |
| MOBILE-02 | Nuevo / editar deudor | `02_dialog_nuevo_deudor.png` | §4 MOBILE-02 | exportado |
| MOBILE-03 | Préstamos del deudor | `03_prestamos_deudor.png` | §4 MOBILE-03 | exportado |
| MOBILE-04 | Nuevo préstamo | `04_nuevo_prestamo.png` | §4 MOBILE-04 | exportado |
| MOBILE-05 | Detalle del préstamo (activo) | `05_detalle_prestamo_activo.png` | §4 MOBILE-05 | exportado |
| MOBILE-05b | Detalle del préstamo (pagado) | `05b_detalle_prestamo_pagado.png` | §4 MOBILE-05b | opcional |
| MOBILE-06 | Registrar abono | `06_sheet_registrar_abono.png` | §4 MOBILE-06 | exportado |
| MOBILE-07 | Permisos de ayudantes | `07_ayudantes_permisos.png` | §4 MOBILE-07 | exportado |

### WEB — `docs/stitch_daily_lending/WEB/` (1280×900)

| ID | Nombre pantalla | Archivo | Prompt | Estado |
|----|-----------------|---------|--------|--------|
| WEB-01 | Listado de deudores | `01_listado_deudores.png` | §4 WEB-01 | exportado |
| WEB-02 | Nuevo / editar deudor | `02_dialog_nuevo_deudor.png` | §4 WEB-02 | exportado |
| WEB-03 | Préstamos del deudor | `03_prestamos_deudor.png` | §4 WEB-03 | exportado |
| WEB-04 | Nuevo préstamo | `04_nuevo_prestamo.png` | §4 WEB-04 | exportado |
| WEB-05 | Detalle del préstamo | `05_detalle_prestamo.png` | §4 WEB-05 | exportado |
| WEB-06 | Registrar abono | `06_modal_registrar_abono.png` | §4 WEB-06 | exportado |
| WEB-07 | Permisos de ayudantes | `07_ayudantes_permisos.png` | §4 WEB-07 | exportado |

---

## 4. Prompts por pantalla

Copia **§1 Global** + **un bloque** a la vez. Adjunta `reference_png` si refinás.

---

### MOBILE-01 — Listado deudores

```yaml
id: MOBILE-01
platform: mobile
frame: 360x800
reference_png: docs/stitch_daily_lending/MOBILE/01_listado_deudores.png
output_filename: 01_listado_deudores.png
pattern: CustomScaffold — AppBar primary + back, SIN bottom nav
flutter: DailyLendingPage / DailyLendingBodyMobile
```

**prompt_deepseek:**

> Pantalla móvil 360×800 «Cobra diarios». AppBar `#153998`, título blanco «Cobra diarios», flecha atrás. Body fondo `#F8F9FC`, padding 16px. Campo búsqueda «Buscar deudor» con lupa. Card KPI: icono alcancía, label «Total por cobrar», monto `$ 2.450.000` grande (Manrope 28px o verde `#2E7D32`). Lista scrolleable mínimo 4 tarjetas deudor: nombre bold, subtítulo teléfono/dirección gris, trailing pendiente en primary bold (ej. `$ 385.000`). Cards blancas, borde `#E0E0E0`, radius 12px. FAB inferior derecho extended «Nuevo deudor» icono person_add color primary. **Sin** bottom navigation bar. Blue Chip Ledger únicamente.

---

### MOBILE-02 — Diálogo nuevo deudor

```yaml
id: MOBILE-02
reference_png: docs/stitch_daily_lending/MOBILE/02_dialog_nuevo_deudor.png
output_filename: 02_dialog_nuevo_deudor.png
pattern: CustomAlertDialog sobre overlay dimmed
flutter: LoanBorrowerFormDialog
```

**prompt_deepseek:**

> Modal centrado «Nuevo deudor» (variante «Editar deudor» mismo layout). Card blanca radius 16px. Campos: Nombre completo; Dirección; Teléfono de contacto. Botón outlined «Capturar ubicación» con icono pin; chip opcional «Ubicación capturada». Pie: CANCELAR outlined + GUARDAR primary `#153998`. Fondo página difuminado detrás. CustomAlertDialog style. Sin bottom nav.

---

### MOBILE-03 — Préstamos del deudor

```yaml
id: MOBILE-03
reference_png: docs/stitch_daily_lending/MOBILE/03_prestamos_deudor.png
output_filename: 03_prestamos_deudor.png
pattern: CustomScaffold + FAB
flutter: BorrowerLoansPage / BorrowerLoansBodyMobile
```

**prompt_deepseek:**

> Pantalla «Carlos Mendoza». AppBar: título nombre, icono editar derecha, back izquierda. Body: dirección; fila botones outlined «WhatsApp» y «Maps»; «Saldo activo: $ 385.000» primary bold. Lista cards préstamo: título `$ 500.000 · 10%`, subtítulo «Activo · Fijo», trailing `$ 385.000`; segundo ítem «Pagado» con badge verde y `$ 0`. FAB «Nuevo préstamo». Sin bottom nav. 360×800.

---

### MOBILE-04 — Nuevo préstamo

```yaml
id: MOBILE-04
reference_png: docs/stitch_daily_lending/MOBILE/04_nuevo_prestamo.png
output_filename: 04_nuevo_prestamo.png
pattern: CustomScaffold scroll columna única
flutter: CreateLoanPage / CreateLoanBodyMobile
```

**prompt_deepseek:**

> Formulario móvil «Nuevo préstamo», scroll vertical. AppBar + back. Campos: Monto a prestar COP (grande); Porcentaje interés default «10»; segmented Fijo|Variable (Fijo ON); segmented Días|Meses (Meses ON); cantidad «1»; número cuotas «3»; dropdown «Cuenta de desembolso» «Caja Principal · $ 800.000». Sección «Resumen del préstamo»: filas Capital `$ 500.000`, Interés `$ 50.000`, Total `$ 550.000`; tabla 3 cuotas (Cuota, Vence, Capital, Interés, Total). Botón footer «Crear préstamo y desembolsar» primary ancho. Sin bottom nav.

---

### MOBILE-05 — Detalle préstamo activo

```yaml
id: MOBILE-05
reference_png: docs/stitch_daily_lending/MOBILE/05_detalle_prestamo_activo.png
output_filename: 05_detalle_prestamo_activo.png
pattern: CustomScaffold + scroll
flutter: LoanDetailPage / LoanDetailBodyMobile
```

**prompt_deepseek:**

> Detalle préstamo ACTIVO. AppBar «Detalle del préstamo», icono PDF exportar derecha. Card resumen: Carlos Mendoza; filas Capital, Interés, Total, Pagado, **Pendiente** destacado primary. Botón primary «Registrar abono». Sección «Plan de cuotas» 3 filas. «Historial de abonos» con 1 abono o vacío gris. 360×800 scroll. Sin bottom nav.

---

### MOBILE-05b — Detalle préstamo pagado (opcional)

```yaml
id: MOBILE-05b
output_filename: 05b_detalle_prestamo_pagado.png
```

**prompt_deepseek:**

> Igual MOBILE-05 pero préstamo liquidado: Pendiente `$ 0`, badge verde «Pagado», sin botón «Registrar abono». Historial con varios abonos.

---

### MOBILE-06 — Sheet registrar abono

```yaml
id: MOBILE-06
reference_png: docs/stitch_daily_lending/MOBILE/06_sheet_registrar_abono.png
output_filename: 06_sheet_registrar_abono.png
pattern: RoundedDraggableSheetShell ~72% alto
flutter: RegisterLoanPaymentSheet
```

**prompt_deepseek:**

> Bottom sheet «Registrar abono». Handle `#C4C5D4`, título fijo. «Pendiente: $ 385.000» primary. Dropdown método Efectivo/Banco; dropdown cuenta; input monto COP. Footer fila: «Pagar total» outlined + «Registrar» primary. Sheet blanco top radius 22px, overlay difuminado. 360×800.

---

### MOBILE-07 — Permisos ayudantes (opcional)

```yaml
id: MOBILE-07
output_filename: 07_ayudantes_permisos.png
flutter: AssistantsManagementPage / AssistantPermissionsSection
```

**prompt_deepseek:**

> Pantalla «Ayudantes», tarjeta ayudante expandida. Nombre, email, dropdown caja menor. Sección «Permisos» con grupos Operación / Inventario / Finanzas; switches; «Cobra diarios» ON en Operación. Switch activo primary `#153998`. 360×800. (Puede mostrar AppBar estándar de ayudantes.)

---

### WEB-01 — Listado deudores

```yaml
id: WEB-01
platform: web
frame: 1280x900
reference_png: docs/stitch_daily_lending/WEB/01_listado_deudores.png
output_filename: 01_listado_deudores.png
pattern: CustomScaffold web — SIN NavigationRail
flutter: DailyLendingBodyWeb
```

**prompt_deepseek:**

> Web desktop 1280×900 «Cobra diarios». Header: back + título, padding horizontal ~140px. Fila: búsqueda ancha (flex 2) + card KPI «Total por cobrar $ 2.450.000» (flex 1). Tabla ancho completo: columnas Deudor | Teléfono | Dirección | Por cobrar; mínimo 5 filas; hover fila `#ECF2FF`. Botón primary top-right «+ Nuevo deudor». Fondo `#F8F9FC`. **Sin** sidebar ni NavigationRail.

---

### WEB-02 — Modal nuevo deudor

```yaml
id: WEB-02
reference_png: docs/stitch_daily_lending/WEB/02_dialog_nuevo_deudor.png
output_filename: 02_dialog_nuevo_deudor.png
```

**prompt_deepseek:**

> Modal web centrado ~480px «Nuevo deudor», overlay 40%. Mismos campos que móvil. Botones alineados derecha: Cancelar | Guardar. 1280×900.

---

### WEB-03 — Préstamos del deudor

```yaml
id: WEB-03
reference_png: docs/stitch_daily_lending/WEB/03_prestamos_deudor.png
output_filename: 03_prestamos_deudor.png
flutter: BorrowerLoansBodyWeb
```

**prompt_deepseek:**

> Web «Carlos Mendoza». Header nombre + editar + botón primary «Nuevo préstamo». Card contacto horizontal: dirección, chips WhatsApp/Maps, saldo activo grande. Tabla: Capital | Interés % | Modo | Estado | Pendiente; badges Activo/Pagado. 1280×900, sin rail.

---

### WEB-04 — Nuevo préstamo (2 columnas)

```yaml
id: WEB-04
reference_png: docs/stitch_daily_lending/WEB/04_nuevo_prestamo.png
output_filename: 04_nuevo_prestamo.png
flutter: CreateLoanBodyWeb
```

**prompt_deepseek:**

> Web «Nuevo préstamo» **dos columnas**. Izquierda ~400px: todos los campos del formulario. Derecha: card «Resumen del préstamo» con totales + tabla cuotas amplia + botón «Crear préstamo y desembolsar» al pie columna derecha. Gap 32px. Contenido centrado max ~1200px. 1280×900.

---

### WEB-05 — Detalle préstamo (2 columnas)

```yaml
id: WEB-05
reference_png: docs/stitch_daily_lending/WEB/05_detalle_prestamo.png
output_filename: 05_detalle_prestamo.png
flutter: LoanDetailBodyWeb
```

**prompt_deepseek:**

> Web detalle préstamo dos columnas. Izquierda ~320px sticky: card resumen + botón «Registrar abono». Derecha: tablas «Plan de cuotas» y «Historial de abonos» (5 columnas en abonos). AppBar con export PDF. 1280×900.

---

### WEB-06 — Modal registrar abono

```yaml
id: WEB-06
reference_png: docs/stitch_daily_lending/WEB/06_modal_registrar_abono.png
output_filename: 06_modal_registrar_abono.png
```

**prompt_deepseek:**

> Modal web centrado ~520px «Registrar abono» (no bottom sheet). Pendiente destacado, selects, input monto, botones Pagar total + Registrar. 1280×900 overlay.

---

### WEB-07 — Permisos ayudantes (opcional)

```yaml
id: WEB-07
output_filename: 07_ayudantes_permisos.png
```

**prompt_deepseek:**

> Web lista ayudantes con tarjeta ancha: datos + caja menor + grid switches permisos agrupados. «Cobra diarios» visible en grupo Operación. 1280×900.

---

## 5. Prompts de corrección rápida

| Problema en el PNG | Texto a pegar en Stitch |
|--------------------|-------------------------|
| Aparece bottom nav o rail | «Quita bottom navigation y NavigationRail; solo AppBar con back» |
| CTAs amarillos/dorados | «Botones solo #153998; prohibido dorado» |
| Tabla estrecha en web | «Tabla 100% del contenido; padding lateral 140px» |
| Formulario web en 1 columna | «Dividir en 2 columnas: formulario izquierda, resumen derecha» |
| Montos pequeños | «KPI con Manrope 28px extra bold» |
| Sheet en web para abono | «En web usar modal centrado, no bottom sheet» |

---

## 6. Prompt para Cursor (post-export)

```
Ordena las imágenes de docs/stitch_daily_lending/_incoming/ según MOBILE/DESIGN.md y WEB/DESIGN.md.

Luego alinea lib/modules/daily_lending/ con los mockups Stitch:
- CustomScaffold en todas las pages
- AppDesignColors y AppDesignTextStyles
- Bodies en pages/*_bodies.dart y widgets/shared/
- Referencia: docs/stitch_daily_lending/DEEPSEEK_DESIGN_BRIEF.md y docs/MODULE_DAILY_LENDING.md
```

---

## 7. Orden de exportación recomendado

1. MOBILE-01 + WEB-01 (listado)
2. MOBILE-04 + WEB-04 (nuevo préstamo)
3. MOBILE-05 + WEB-05 (detalle)
4. MOBILE-03 + WEB-03 (préstamos deudor)
5. MOBILE-02 + WEB-02 (diálogo)
6. MOBILE-06 + WEB-06 (abono)
7. MOBILE-07 + WEB-07 (permisos, opcional)
