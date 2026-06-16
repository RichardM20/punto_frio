# Brief de diseño — Módulo Cierre de caja (DeepSeek)

Documento para que **DeepSeek** (u otra IA de imágenes/UI) genere o refine pantallas **idénticas en espíritu** a las referencias en `MOBILE/` y `WEB/`.

**Cómo usar con DeepSeek**

1. Adjunta este archivo completo como contexto.
2. Para cada pantalla, adjunta también el **PNG de referencia** indicado en `reference_png`.
3. Copia el bloque `prompt_deepseek` de esa pantalla.
4. Pide: *«Genera la misma pantalla respetando colores, tipografía y layout; solo mejora [X] si se indica»*.
5. Exporta en el **mismo nombre de archivo** y reemplaza en `MOBILE/` o `WEB/`.

**Implementación Flutter:** colores → `lib/core/theme/app_design_colors.dart`; textos → `lib/core/theme/app_deding_text_styles.dart`. Plan funcional → `.cursor/plans/cierre_caja_diario_aa455f07.plan.md`.

---

## 1. Contexto del producto

- **App:** POS inventario de bebidas, Colombia.
- **Módulo:** Cierre de caja del día (turnos `cash_shifts`, caja mayor, arqueo, Reporte Z).
- **Moneda:** COP, formato `$ 1.234.567` (sin decimales).
- **Idioma UI:** español (Colombia).
- **Estilo:** Corporate Modern, minimalismo funcional, montos muy legibles.
- **Sistema de diseño:** Blue Chip Ledger.

**Roles**

- **Dueño:** cuentas, caja mayor, abrir/cerrar turno, hora recordatorio.
- **Ayudante:** vende solo con turno abierto; no cierra caja.

**Datos de ejemplo (usar en todas las pantallas)**

| Dato | Valor |
|------|--------|
| Caja mayor | Caja Principal |
| Caja auxiliar | Caja auxiliar |
| Saldo caja mayor | $ 800.000 |
| Saldo auxiliar | $ 50.000 |
| Ventas del turno | $ 450.000 |
| Gastos del turno | $ 32.000 |
| Neto | $ 418.000 |
| Esperado caja principal (cierre) | $ 1.218.000 |
| Esperado caja auxiliar | $ 62.000 (web) / $ 50.000 → $ 62.000 con ventas |
| Total esperado | $ 1.268.000 (mobile) / $ 1.280.000 (web) |
| Contado auxiliar (con faltante) | $ 35.000 (mobile) / $ 47.000 (web) |
| Diferencia | −$ 15.000 |
| Usuario | Ángel |
| Fecha turno | 16 jun 2026, 8:00 a. m. – 10:30 p. m. |
| Recordatorio | 10:00 p. m. |

---

## 2. Design system (obligatorio)

### 2.1 Colores — `AppDesignColors`

| Token | Hex | Uso |
|-------|-----|-----|
| primary | `#153998` | Botones primarios, AppBar, iconos marca |
| on-primary | `#FFFFFF` | Texto sobre primary |
| primary-extra-light | `#ECF2FF` | Fondo panel cuentas, info cards, badges |
| primary-dark | `#00174C` | Títulos sobre fondo claro |
| primary-surface | `#DBE1FF` | Acentos suaves |
| background | `#F8F9FC` | Fondo página |
| surface | `#FFFFFF` | Cards, modales, sheets |
| surface-container-low | `#F2F3F6` | Fondo inputs |
| on-surface | `#191C1E` | Texto principal |
| on-surface-variant | `#757575` | Texto secundario, labels |
| on-surface-muted | `#616161` | Notas, hints |
| outline-variant | `#C4C5D4` | Handle sheets, bordes suaves |
| divider | `#E0E0E0` | Separadores |
| success / success-surface / on-success | `#1A8754` / `#E8F5E9` / `#2E7D32` | Turno abierto, «Cuadra», saldos |
| error / error-surface | `#E53935` / `#FFEBEE` | Faltante, errores |
| warning / warning-surface / on-warning | `#F57C00` / `#FFF3E0` / `#EF6C00` | Sobrante, avisos |

**Prohibido:** amarillo/dorado (`#FFD700`) en CTAs; navy distinto de `#153998`; cards oscuras con botones amarillos.

### 2.2 Tipografía — `AppDesignTextStyles`

| Uso | Fuente | Peso | Tamaño |
|-----|--------|------|--------|
| Títulos pantalla / sheet | Inter | 600 | 20px (`semiboldInter20`) |
| Títulos AppBar | Inter | 700 | 20px blanco (`appBarTitle`) |
| Cuerpo, labels | Inter | 400 | 12–14px |
| Labels semibold | Inter | 600 | 12–14px |
| Montos en chips | Inter | 700 | 14px verde `#2E7D32` |
| Totales grandes | Manrope | 800 | 26–28px (`extraBoldManrope28`) |
| Badge pequeño | Inter | 600 | 11px |

### 2.3 Formas y espaciado

| Elemento | Valor |
|----------|--------|
| Input / botón radius | 10px |
| Card radius | 12px |
| Modal radius (web) | 16px |
| Sheet top radius | 22px |
| Sheet handle | 4×40px, `#C4C5D4` |
| Grid base | 8px |
| Padding móvil | 16px |
| Padding web | 24px |
| Ancho contenido web | max 960px centrado |

### 2.4 Componentes recurrentes

- **CustomAlertDialog:** card blanca, título, contenido, `CANCELAR` outlined + `GUARDAR` primary `#153998`.
- **Bottom sheet (móvil):** handle + título fijo + body scroll + footer botón primary ancho completo.
- **Modal (web):** overlay `rgba(0,0,0,0.4)`, card centrada, [X] arriba derecha en wizard.
- **Badge «Caja mayor»:** fondo `#ECF2FF`, texto `#00174C`, sin amarillo.
- **VarianceBadge:** Cuadra (verde) | Sobrante (ámbar) | Faltante (rojo).
- **Info card:** fondo `#ECF2FF`, icono info `#153998`, texto `#00174C` 13px.

### 2.5 Navegación (crítico)

| Contexto | Móvil | Web |
|----------|-------|-----|
| **Home** (inventario) | Bottom bar `#153998`: Inventario · Productos · Ventas · Compras | NavigationRail mismos 4 ítems |
| **CashShiftPage** (04–07, 12) | AppBar «Cierre de caja» + **back**. **SIN** bottom nav | Título + back en body. **SIN** rail |
| **Diálogos / sheets** | Overlay sobre pantalla difuminada | Modal centrado |

Los PNG de referencia a veces muestran tabs «Cierre» o sidebars inventados — **no replicar** en nuevas versiones; usar regla de arriba.

### 2.6 Pantallas SIN mockup (no pedir a DeepSeek)

| ID | Motivo |
|----|--------|
| 01 | Panel cuentas ya en código: `FinancialAccountsSection` |
| 13 | Bloqueo ventas: `CustomAlertDialog` / snackbar en código |
| 14 | Banner recordatorio: custom en `InventoryPage` |

---

## 3. Inventario de referencias PNG

### MOBILE (`docs/stitch_cash_shift/MOBILE/`)

| ID | Archivo | Estado |
|----|---------|--------|
| 02 | `02_dialog_nueva_cuenta.png` | ✓ referencia |
| 03 | `03_dialog_editar_cuenta.png` | ✓ referencia |
| 04 | `04_cash_shift_sin_caja_mayor.png` | ✓ referencia |
| 05 | `05_cash_shift_caja_cerrada.png` | ✓ referencia |
| 06 | `06_sheet_abrir_caja.png` | ✓ referencia |
| 07 | `07_cash_shift_turno_abierto.png` | ✓ referencia |
| 08 | `08_sheet_cierre_paso1_resumen.png` | ✓ referencia |
| 09 | `09_sheet_cierre_paso2_arqueo.png` | ✓ referencia |
| 10 | `10_sheet_cierre_paso3_confirmar.png` | ✓ referencia |
| 11 | `11_sheet_turno_cerrado.png` | ✓ referencia |
| 12 | `12_reporte_z_preview.png` | ✓ referencia |

### WEB (`docs/stitch_cash_shift/WEB/`)

| ID | Archivo | Estado |
|----|---------|--------|
| 02 | `02_dialog_nueva_cuenta.png` | ✓ referencia |
| 03 | `03_dialog_editar_cuenta.png` | ✓ referencia |
| 04 | `04_cash_shift_sin_caja_mayor.png` | ✓ referencia |
| 05 | `05_cash_shift_caja_cerrada.png` | ✓ referencia |
| 06 | `06_modal_abrir_caja.png` | ✓ referencia |
| 07 | `07_cash_shift_turno_abierto.png` | ✓ referencia |
| 08 | `08_modal_cierre_paso1_resumen.png` | ✓ referencia |
| 09 | `09_modal_cierre_paso2_arqueo.png` | ✓ referencia |
| 10 | `10_modal_cierre_paso3_confirmar.png` | ✓ referencia |
| 11 | `11_modal_turno_cerrado.png` | ✓ referencia |
| 12 | `12_reporte_z_preview.png` | ✓ referencia |

---

## 4. Prompts por pantalla

Copia **un bloque a la vez** + adjunta el `reference_png`.

---

### MOBILE-02 — Nueva cuenta

```yaml
id: MOBILE-02
platform: mobile
frame: 360x800
reference_png: docs/stitch_cash_shift/MOBILE/02_dialog_nueva_cuenta.png
output_filename: 02_dialog_nueva_cuenta.png
pattern: CustomAlertDialog (solo el modal, fondo transparente o blur suave)
```

**prompt_deepseek:**

> Modal «Nueva cuenta» para app POS Colombia. Card blanca centrada, radius 12px. Título Inter semibold 20px `#191C1E`. Campos apilados spacing 12px: (1) Label «Nombre», input fondo `#F2F3F6` placeholder «Ej: Caja principal». (2) Label «Tipo», dropdown «Efectivo» con chevron. (3) Label «Saldo inicial (COP)», input `$ 0`. (4) Fila switch OFF «Usar como caja mayor» + texto ayuda 12px `#757575`: «Designa esta cuenta como caja principal del negocio.» Footer: botón outlined «Cancelar» + primary `#153998` «Guardar». Sin bottom nav. Colores solo Blue Chip Ledger. Igual al PNG de referencia adjunto.

---

### MOBILE-03 — Editar cuenta

```yaml
id: MOBILE-03
reference_png: docs/stitch_cash_shift/MOBILE/03_dialog_editar_cuenta.png
output_filename: 03_dialog_editar_cuenta.png
```

**prompt_deepseek:**

> Modal «Editar cuenta». Campos: Nombre editable «Caja Principal»; switch ON «Usar como caja mayor» azul `#153998` + texto ayuda; solo lectura TIPO «Efectivo», SALDO ACTUAL `$ 800.000`; nota italic «El tipo y el saldo no se editan si la cuenta tiene movimientos.» Botones Cancelar / Guardar. Badge caja mayor fondo `#ECF2FF` texto `#00174C` si aplica. Replicar referencia adjunta pixel a pixel en estructura.

---

### MOBILE-04 — Sin caja mayor

```yaml
id: MOBILE-04
frame: 360x800
reference_png: docs/stitch_cash_shift/MOBILE/04_cash_shift_sin_caja_mayor.png
output_filename: 04_cash_shift_sin_caja_mayor.png
pattern: CustomScaffold — AppBar + back, SIN bottom nav
```

**prompt_deepseek:**

> Pantalla móvil 360×800 «Cierre de caja». AppBar blanco: flecha back + título semibold. Fondo `#F8F9FC`. Empty state centrado: icono wallet outline `#153998` en círculo `#ECF2FF` 64px; título «Configura una caja mayor»; párrafo gris «Para abrir turnos de caja, designa una cuenta de efectivo como caja mayor en el panel de cuentas.»; botón primary ancho «Ir a cuentas →». **No** bottom navigation bar. Igual referencia adjunta.

---

### MOBILE-05 — Caja cerrada

```yaml
id: MOBILE-05
reference_png: docs/stitch_cash_shift/MOBILE/05_cash_shift_caja_cerrada.png
```

**prompt_deepseek:**

> Pantalla «Cierre de caja», turno cerrado. AppBar + back. Card blanca: icono candado, «Caja cerrada», «Último cierre: 15 jun 2026, 10:15 p. m. · por Ángel». Botón primary grande «Abrir caja» icono lock_open. Sección «Historial de turnos» + link «Ver todo»: tile verde «Cuadrado $ 0»; tile rojo «Faltante −$ 15.000». Sin bottom nav. Primary `#153998`. Referencia adjunta.

---

### MOBILE-06 — Sheet abrir caja

```yaml
id: MOBILE-06
reference_png: docs/stitch_cash_shift/MOBILE/06_sheet_abrir_caja.png
pattern: RoundedDraggableSheetShell ~70% alto
```

**prompt_deepseek:**

> Bottom sheet móvil «Abrir caja». Handle `#C4C5D4`, título fijo semibold 20px. Info card `#ECF2FF`: «Se registrarán ventas y movimientos en este turno hasta que cierres la caja.» Lista solo cuentas efectivo: «Caja Principal» badge CAJA MAYOR `#ECF2FF`; saldo actual `$ 800.000`; input apertura `$ 800.000`. «Caja auxiliar» saldo `$ 50.000`, apertura editable. Banner error opcional rosa: «Ya hay un turno abierto…» Footer: Cancelar outlined + «Abrir turno» primary. Referencia adjunta.

---

### MOBILE-07 — Turno abierto

```yaml
id: MOBILE-07
reference_png: docs/stitch_cash_shift/MOBILE/07_cash_shift_turno_abierto.png
```

**prompt_deepseek:**

> Pantalla turno abierto. AppBar back «Cierre de caja». Banner `#E8F5E9`: «Turno abierto desde 16 jun 2026, 8:00 a. m. · Ángel». Card: «Caja mayor — Caja Principal», badge, saldo Manrope 28px `$ 800.000`. Tres chips Ventas `$ 450.000` / Gastos `$ 32.000` rojo / Neto `$ 418.000`. Botón «Cerrar caja» primary ancho; outlined «Ver movimientos del turno». Pie: «Recordatorio de cierre» switch ON + hora `10:00 p. m.` + nota pequeña móvil vs web. **Sin** bottom nav ni tab «Cierre» inventado. Referencia adjunta (ignorar navbar si aparece en PNG viejo).

---

### MOBILE-08 — Cierre paso 1

```yaml
id: MOBILE-08
reference_png: docs/stitch_cash_shift/MOBILE/08_sheet_cierre_paso1_resumen.png
```

**prompt_deepseek:**

> Sheet «Cerrar caja» paso 1/3 «Resumen». Stepper 1 activo. Texto: «Revisa los movimientos de hoy antes del conteo físico.» Cards por cuenta: Apertura, +Ventas, +Ingresos, −Gastos, −Compras, Esperado bold. Caja Principal esperado `$ 1.218.000`. Pie sticky «TOTAL ESPERADO» `$ 1.268.000` Manrope 24px. Botón «Continuar al arqueo». Referencia adjunta.

---

### MOBILE-09 — Cierre paso 2 arqueo

```yaml
id: MOBILE-09
reference_png: docs/stitch_cash_shift/MOBILE/09_sheet_cierre_paso2_arqueo.png
```

**prompt_deepseek:**

> Sheet paso 2/3 «Arqueo». «Ingresa el dinero físico encontrado en cada caja.» Caja Principal: esperado `$ 1.218.000`, contado `$ 1.218.000`, badge verde «Cuadra». Caja auxiliar: borde rojo, contado `$ 35.000`, badge «Faltante −$ 15.000». Textarea obligatorio «Notas». Pie «Diferencia total: −$ 15.000» rojo. Botón «Continuar» primary. Referencia adjunta.

---

### MOBILE-10 — Cierre paso 3 confirmación

```yaml
id: MOBILE-10
reference_png: docs/stitch_cash_shift/MOBILE/10_sheet_cierre_paso3_confirmar.png
```

**prompt_deepseek:**

> Sheet paso 3/3 «Confirmación». Card resumen: período, caja mayor, esperado `$ 1.268.000`, contado `$ 1.253.000`, diferencia `−$ 15.000` rojo, notas en caja gris. Checkbox «Confirmo el cierre del turno». Botones «Volver» outlined + «Cerrar caja» primary con icono lock. Referencia adjunta.

---

### MOBILE-11 — Turno cerrado éxito

```yaml
id: MOBILE-11
reference_png: docs/stitch_cash_shift/MOBILE/11_sheet_turno_cerrado.png
```

**prompt_deepseek:**

> Sheet éxito post-cierre. Check verde grande. «Turno cerrado correctamente» o «Cierre de Caja Exitoso». Resumen: fecha cierre, diferencia `−$ 15.000`, notas cajero. Aviso: ventas bloqueadas hasta nuevo turno. Botones «Compartir PDF (Reporte Z)» primary + «Ver resumen» outlined. Sin amarillo. Referencia adjunta.

---

### MOBILE-12 — Reporte Z

```yaml
id: MOBILE-12
reference_png: docs/stitch_cash_shift/MOBILE/12_reporte_z_preview.png
```

**prompt_deepseek:**

> Vista scroll «Reporte Z — Cierre de caja». Header primary blanco: negocio · 16 jun 2026. Secciones card: Período turno; Ventas `$ 450.000` desglose efectivo/banco; Otros movimientos gastos `−$ 32.000`; Tabla arqueo Esperado|Contado|Diferencia; bloque caja mayor `#ECF2FF`. Footer «Descargar PDF» + «Compartir». AppBar back. Sin bottom nav. Referencia adjunta.

---

### WEB-02 — Nueva cuenta

```yaml
id: WEB-02
frame: 1280x900
reference_png: docs/stitch_cash_shift/WEB/02_dialog_nueva_cuenta.png
output_filename: 02_dialog_nueva_cuenta.png
```

**prompt_deepseek:**

> Modal web centrado ~480px «Nueva cuenta». [X] arriba derecha. Mismos campos que mobile-02. Botones alineados derecha: Cancelar outlined + Guardar `#153998`. Inputs fondo `#F2F3F6` radius 10px. Igual referencia WEB adjunta.

---

### WEB-03 — Editar cuenta

```yaml
id: WEB-03
reference_png: docs/stitch_cash_shift/WEB/03_dialog_editar_cuenta.png
```

**prompt_deepseek:**

> Modal web «Editar cuenta» como MOBILE-03 pero ancho 480px, [X] cerrar, fondo app difuminado «Cierre de caja». Referencia WEB adjunta.

---

### WEB-04 — Sin caja mayor

```yaml
id: WEB-04
reference_png: docs/stitch_cash_shift/WEB/04_cash_shift_sin_caja_mayor.png
```

**prompt_deepseek:**

> Web 1280×900. **Sin** sidebar inventado. Opcional: rail solo si es el de 4 ítems (Inventario/Productos/Ventas/Compras) del home — preferible **solo** empty state centrado con back «Cierre de caja» y CTA «Ir a cuentas». Icono wallet, mismos textos que MOBILE-04. Referencia adjunta (omitir rail si no está en home real).

---

### WEB-05 — Caja cerrada

```yaml
id: WEB-05
reference_png: docs/stitch_cash_shift/WEB/05_cash_shift_caja_cerrada.png
```

**prompt_deepseek:**

> Web caja cerrada. Layout 2 columnas: izq card candado + «Abrir caja»; der historial turnos badges Cuadrado/Faltante. **No** sidebar «POS Colombia» ni tab Cierre amarillo. Título «Cierre de caja» + back en body. Referencia adjunta simplificada sin navegación inventada.

---

### WEB-06 — Modal abrir caja

```yaml
id: WEB-06
reference_png: docs/stitch_cash_shift/WEB/06_modal_abrir_caja.png
```

**prompt_deepseek:**

> Modal centrado ~520px «Abrir caja», overlay oscuro. Info banner primary. Cuentas efectivo con saldos y inputs COP. Error «Ya hay un turno abierto». Cancelar + Abrir turno. Igual MOBILE-06 en modal. Referencia adjunta.

---

### WEB-07 — Turno abierto

```yaml
id: WEB-07
reference_png: docs/stitch_cash_shift/WEB/07_cash_shift_turno_abierto.png
```

**prompt_deepseek:**

> Web 1280×900, contenido max 960px. 2 columnas: izq banner verde + card caja mayor `$ 800.000` + ventas/gastos/neto + botones; der historial + recordatorio switch 10:00 p. m. **Sin** sidebar Tablero/Reportes fiscales. **Sin** card marketing oscura. Referencia adjunta depurada.

---

### WEB-08 — Modal cierre paso 1

```yaml
id: WEB-08
reference_png: docs/stitch_cash_shift/WEB/08_modal_cierre_paso1_resumen.png
modal_width: 640px
```

**prompt_deepseek:**

> Modal 640px paso 1/3. Tabla horizontal: Cuenta | Apertura | +Ventas | +Ingresos | −Gastos | −Compras | Esperado. Filas Caja Principal ★ y Caja auxiliar. Fila total `#ECF2FF` `$ 1.280.000`. [X], stepper, «Continuar al arqueo». Referencia adjunta.

---

### WEB-09 — Modal cierre paso 2

```yaml
id: WEB-09
reference_png: docs/stitch_cash_shift/WEB/09_modal_cierre_paso2_arqueo.png
modal_width: 720px
```

**prompt_deepseek:**

> Modal 720px paso 2/3 arqueo. Tabla CUENTA | ESPERADO | CONTADO (input) | DIFERENCIA. Cuadra verde / Faltante rojo borde fila. Notas obligatorias. Barra «Diferencia total −$ 15.000». Volver + Continuar. Referencia adjunta.

---

### WEB-10 — Modal cierre paso 3

```yaml
id: WEB-10
reference_png: docs/stitch_cash_shift/WEB/10_modal_cierre_paso3_confirmar.png
modal_width: 640px
```

**prompt_deepseek:**

> Modal 640px paso 3/3. Resumen 2 columnas período/caja/usuario vs montos. Notas. Checkbox confirmación. Volver + Cerrar caja lock. Referencia adjunta.

---

### WEB-11 — Éxito cierre

```yaml
id: WEB-11
reference_png: docs/stitch_cash_shift/WEB/11_modal_turno_cerrado.png
```

**prompt_deepseek:**

> Modal ~480px éxito. Check verde, resumen, diferencia, Compartir PDF Z + Ver detalle. Bloqueo ventas. Referencia adjunta.

---

### WEB-12 — Reporte Z

```yaml
id: WEB-12
reference_png: docs/stitch_cash_shift/WEB/12_reporte_z_preview.png
```

**prompt_deepseek:**

> Web preview Reporte Z ancho 720px o página centrada. Header primary, secciones como MOBILE-12, botones Descargar PDF / Compartir. Sin top nav inventada Ventas/Cierre/Historial. Referencia adjunta.

---

## 5. Prompt maestro (pegar una vez al inicio de sesión DeepSeek)

```
Eres diseñador UI para app Flutter POS (Colombia). Sistema Blue Chip Ledger.
REGLAS GLOBALES:
- Primary SOLO #153998. Fondo página #F8F9FC. Cards #FFFFFF. Panel cuentas #ECF2FF.
- Tipografía: Inter cuerpo; Manrope totales grandes.
- COP: $ 1.234.567 sin decimales.
- CashShiftPage: AppBar/back, SIN bottom nav móvil ni NavigationRail web.
- Home: bottom nav o rail con Inventario, Productos, Ventas, Compras únicamente.
- Prohibido: dorado en CTAs, sidebars nuevos, dashboards de cuentas, % vs ayer.
- Cada pantalla debe parecerse al PNG de referencia que adjunto en estructura, colores y jerarquía.
- Datos de ejemplo: Caja Principal $800.000, ventas $450.000, gastos $32.000, faltante −$15.000, usuario Ángel, 16 jun 2026.

Trabajaré pantalla por pantalla con el brief DEEPSEEK_DESIGN_BRIEF.md.
```

---

## 6. Checklist post-generación

- [ ] ¿Primary es `#153998` y no otro azul/amarillo?
- [ ] ¿Montos en formato COP correcto?
- [ ] ¿CashShiftPage sin nav inventada?
- [ ] ¿Sheets con handle y footer primary?
- [ ] ¿Badges Cuadra/Faltante con colores semánticos?
- [ ] ¿Nombre archivo igual al del brief?
- [ ] ¿Guardado en `MOBILE/` o `WEB/` correcto?

---

## 7. Archivos relacionados

| Archivo | Uso |
|---------|-----|
| `README.md` | Flujo exportación y pantallas por código |
| `MOBILE/DESIGN.md` | Tokens YAML mobile + checklist |
| `WEB/DESIGN.md` | Tokens YAML web + modales |
| `lib/core/theme/app_design_colors.dart` | Fuente de verdad colores |
| `lib/core/theme/app_deding_text_styles.dart` | Fuente de verdad tipografía |
