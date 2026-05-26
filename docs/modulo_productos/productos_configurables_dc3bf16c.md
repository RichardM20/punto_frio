---
name: Productos configurables
overview: "Módulo Configurar Producto según docs/modulo_productos: presentaciones dinámicas (+ AÑADIR), unidad base (unidad/gramos/mililitros), categorías fijas (+ Otros con texto libre), toggles frío/clima con precio único por defecto, calculadora de precios y margen prom. en COP."
todos:
  - id: spec-doc
    content: MODULE_SPEC.md con reglas de visibilidad toggles, fórmulas de precio y pie de sheet (margen prom. en COP)
    status: completed
  - id: variation-visibility
    content: "Modos UI: ambos OFF (default)=precio/margen únicos; uno o ambos ON=campos fría/clima etiquetados"
    status: completed
  - id: category-catalog
    content: Catálogo 10 categorías + dropdown; si otros, input category_other_label requerido
    status: completed
  - id: base-unit-catalog
    content: Unidad base + plantillas presentación por tipo + títulos sección + prefill factor conversión
    status: completed
  - id: domain-sale-presentations
    content: SalePresentation (márgenes %, precios COP; costo presentación derivado) + ProductModel v2
    status: completed
  - id: ui-configure-product
    content: principal_page (descripción, cards condicionales) + sheet scrollable con resumen COP
    status: completed
  - id: pricing-calculator
    content: costo base en principal; costo presentación = base × factor; precio por margen o manual
    status: completed
  - id: stock-calculator
    content: Calculadora stock = 1 fila por sale_presentation + total + stock_quantity Firestore
    status: completed
  - id: edit-stability
    content: Binding alta limpia, normalizeCostReferenceTemplateId, hydrate stock al editar
    status: completed
  - id: persist-firestore
    content: Alta y edición ProductModel v2 + price_is_manual + rutas GetX
    status: completed
  - id: sale-configurable
    content: Venta con sale_presentations (sheet, carrito, resumen, Firestore detail)
    status: completed
  - id: primary-onboarding
    content: Alta principal openConfigureProductPage (Inventario + FAB Productos)
    status: completed
  - id: purchase-configurable
    content: Compra con salePresentations (sheet, carrito, PurchasePage UI)
    status: completed
  - id: debt-configurable
    content: Fiado según salePresentations (sheet, Firestore sale_presentation, salto 1 presentación)
    status: completed
  - id: tests-docs
    content: flutter test + PROJECT_CONTEXT + docs/modulo_productos
    status: completed
  - id: purchase-history-ui
    content: Historial compra UI con presentation_name y sale_presentation (PurchaseDetailModel)
    status: pending
  - id: purchase-weighted-preview-config
    content: Vista previa compra costo/precios al confirmar para sale_presentations
    status: pending
  - id: sale-configurable-e2e
    content: Test E2E saveSale línea configurable (fake Firestore)
    status: pending
  - id: sales-history-category-filter
    content: Filtro por categoría en historial de ventas (chips + Ver más sheet + snapshot category_id)
    status: completed
isProject: false
---

# Roadmap: módulo Configurar Producto (`docs/modulo_productos`)

## Documentación UI implementada

| Doc | Contenido |
|-----|-----------|
| **[`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md)** | **Handoff:** lo hecho, pendiente priorizado, cómo retomar |
| [`UI_IMPLEMENTACION.md`](UI_IMPLEMENTACION.md) | Widgets, rutas, matriz plan ↔ código |
| [`MODULE_SPEC.md`](MODULE_SPEC.md) | Reglas borrador y validación |

Código: `lib/modules/inventory/products/` (`CreateProductPage`, cards, `add_presentation/`).

---

## Referencia de diseño (fuente de verdad)

| Archivo | Rol |
|---------|-----|
| [`principal_page.png`](docs/modulo_productos/principal_page.png) | Pantalla **Configurar Producto** (scroll completo) |
| [`botton_sheet_desing.png`](docs/modulo_productos/botton_sheet_desing.png) | Bottom sheet **Agregar Presentación** — parte superior (formulario + dynamic pricing inicial) |
| [`botton_shett_scroll.png`](docs/modulo_productos/botton_shett_scroll.png) | Mismo sheet **al final del scroll** — resumen calculado + botones fijos |

Los tres mockups son **un solo flujo**; el sheet es **scrollable** (`SingleChildScrollView` + pie fijo o botones al final del scroll según implementación).

---

## Regla central: atributos de variación → modo de precios

Los toggles en `principal_page` son el **estado maestro**. Por defecto **ambos OFF** (`sell_cold = false`, `sell_ambient = false`).

### Cuatro modos de UI (matriz de toggles)

| Frío | Clima | Modo | Campos de precio / margen |
|:----:|:-----:|------|---------------------------|
| OFF | OFF | **Precio único (default)** | **Un** input **Precio** + **un** **Margen (%)** + **una** tarjeta Dynamic Pricing **sin** etiquetas fría/clima |
| ON | OFF | Solo frío | **MARGEN FRÍA**, **PRECIO VENTA FRÍA** (con icono/copy de nevera) |
| OFF | ON | Solo clima | **MARGEN CLIMA**, **PRECIO VENTA AL CLIMA** (con icono/copy de estantería) |
| ON | ON | Dual temperatura | Ambos pares etiquetados (como mockups con los dos toggles ON) |

```mermaid
flowchart TD
  bothOff[Ambos OFF default]
  single[Un precio un margen sin label temp]
  coldOnly[Solo frio ON]
  ambOnly[Solo clima ON]
  dual[Ambos ON]
  bothOff --> single
  coldOnly --> coldFields[Campos Precio/Margen Fria]
  ambOnly --> ambFields[Campos Precio/Margen Clima]
  dual --> bothFields[Campos fria y clima]
```

**Copy en modo único (ambos OFF):** usar etiquetas neutras, por ejemplo **«Precio de venta»**, **«Margen (%)»**, **«MARGEN EST.»** en la tarjeta Dynamic Pricing — **sin** «fría», «clima», «Caliente» ni iconos de nieve/sol en esos campos.

### Dónde aplica la visibilidad

**1. Pantalla principal — tarjetas de presentación**

- Siempre: Nombre, Conversión (Unds), eliminar.
- **Ambos OFF:** un solo campo **Precio** (sin subtítulo de temperatura).
- **Solo frío ON:** solo **Precio fría** (etiquetado).
- **Solo clima ON:** solo **Precio clima** (etiquetado).
- **Ambos ON:** **Precio fría** + **Precio clima** (dos columnas).

**2. Bottom sheet** (`botton_sheet_desing.png` + scroll)

| Modo | Márgenes | Dynamic Pricing |
|------|----------|-----------------|
| Ambos OFF | Un **Margen (%)** | Una tarjeta **Precio de venta** |
| Solo frío | MARGEN FRÍA (%) | PRECIO VENTA FRÍA |
| Solo clima | MARGEN CLIMA (%) | PRECIO VENTA AL CLIMA |
| Ambos ON | MARGEN FRÍA + MARGEN CLIMA | Dos tarjetas etiquetadas |

**Margen de Ganancia Prom. (scroll):** en modo único = margen bruto COP de ese único canal; en dual = promedio COP de canales activos (regla anterior).

El sheet comparte estado con el padre. Al **activar** un toggle desde modo único: mostrar campos nuevos; decidir si el precio único se **copia** al canal recién habilitado o se pide reingreso (documentar en MODULE_SPEC; sugerencia: copiar al primer canal activado y vaciar `price_single`).

Al **pasar de dual a ambos OFF:** consolidar a un solo precio (p. ej. precio clima si existe, si no precio fría) y limpiar campos de temperatura en borrador.

**3. Venta**

| Modo producto | Flujo |
|---------------|--------|
| Ambos OFF | Sin paso temperatura; precio único por presentación |
| Un toggle ON | Sin paso temperatura; usar ese canal |
| Ambos ON | Paso temperatura + precio según fría/clima |

### Persistencia según modo

- **Modo único:** `price_single_cop`, `margin_single_percent` (o nombres acordados en spec); `price_cold_*` / `price_ambient_*` = null.
- **Modo dual / un canal:** campos `*_cold_*` / `*_ambient_*` como en plan; `price_single_*` = null.

Campo derivado recomendado: `pricing_mode`: `single` | `cold_only` | `ambient_only` | `dual` (calculado al guardar desde toggles) para lectura rápida en venta.

**Legacy cerveza:** al migrar en lectura, si existen `unit_fria` y `unit_Caliente` → `sell_cold = true`, `sell_ambient = true` (modo dual), no modo único.

---

## Pantalla principal — `Configurar Producto`

### Datos básicos

- Nombre del producto (requerido).
- **Categoría** — dropdown con **lista fija** (Fase 1); ver catálogo abajo. Valor persistido: `category_id`. Por defecto en producto nuevo: **`otros`**.
- Si `category_id == otros`: mostrar debajo **`CustomTextField`** «Especifique la categoría» (requerido para guardar); texto persistido en `category_other_label`. Al cambiar a otra categoría del dropdown, ocultar el input y **no** persistir `category_other_label` (null en Firestore).
- **Unidad base** — dropdown con **lista fija de 3** (Fase 1); ver catálogo abajo. Persiste `base_unit_type`. Por defecto producto nuevo: **`unidad`**.
- **Costo por unidad base** — `PriceInputField` en pantalla principal (no en el bottom sheet). Etiqueta según tipo: «Costo por unidad (COP)» / «Costo por gramo (COP)» / «Costo por mililitro (COP)». Persiste `cost_per_base_unit_cop`. Ayuda: al definir presentaciones se usará para calcular costo por presentación y sugerir precios de venta.
- **Descripción (opcional)** — textarea multilínea, placeholder como en mockup.

### Catálogo de categorías (Fase 1 — lista cerrada)

Válido y recomendado para Fase 1: constantes en código (p. ej. `product_category_catalog.dart`), sin colección Firestore. El dropdown muestra `label` y guarda `id`.

| `category_id` | Etiqueta en UI |
|---------------|----------------|
| `cervezas` | Cervezas |
| `gaseosas_jugos` | Gaseosas y jugos |
| `licores` | Licores y vinos |
| `comidas_rapidas` | Comidas rápidas |
| `snacks` | Snacks y pasabocas |
| `lacteos` | Lácteos |
| `abarrotes` | Abarrotes y enlatados |
| `congelados` | Congelados |
| `cigarrillos_tabaco` | Cigarrillos y tabaco |
| `otros` | Otros |

**Uso sugerido por negocio:** cerveza → `cervezas`; alitas → `comidas_rapidas`; rubro no listado → `otros` + texto libre (ej. «Helados», «Farmacia»).

**Categoría «Otros» — UI y validación**

- Visible solo cuando el dropdown está en **Otros**.
- Placeholder: «Ej: Helados, Repuestos, Farmacia…».
- Validación al guardar: no vacío tras `trim`; longitud sugerida 2–60 caracteres.
- En listados/detalle: mostrar `category_other_label` si `category_id == otros`; si no, etiqueta del catálogo.

**Fase 2 (evolutivo):** CRUD de categorías en Firestore y selector editable; hasta entonces solo esta lista + texto libre en Otros.

**Legacy:** productos sin `category_id` → `cervezas`; sin `category_other_label`.

### Catálogo de unidad base (Fase 1 — 3 opciones)

Constantes en código (p. ej. `product_base_unit_catalog.dart`), mismo patrón que categorías. Define **en qué se mide el inventario** (`stock_units`) y el **sufijo** en conversión de presentaciones.

| `base_unit_type` | Etiqueta en UI | Sufijo en presentaciones / stock |
|------------------|----------------|----------------------------------|
| `unidad` | Unidad | **Unds** (unidades / piezas) |
| `gramos` | Gramos | **g** |
| `mililitros` | Mililitros | **ml** |

**Comportamiento**

- `stock_units` siempre es entero en la **unidad base elegida** (1 alita = 1 unidad; 500 g stock = 500 con `gramos`).
- Tarjetas y sheet: conversión mostrada como «6 Unds», «1000 g», «500 ml» según `base_unit_type`.
- Calculadora de stock: filas **solo** por `sale_presentations`; sufijo y total según `base_unit_type`.
- Bottom sheet: plantillas sugeridas según `base_unit_type`; sufijo del factor = Unds / g / ml.
- Al **cambiar** unidad base: actualizar sufijos en calculadora y sheet; aviso si presentaciones existentes no encajan con el nuevo tipo (MODULE_SPEC).

**Legacy:** sin `base_unit_type` → **`unidad`** (cerveza y catálogo actual).

**Título de la sección / dropdown (pantalla principal y bottom sheet)**

| `base_unit_type` | Título de sección «Presentaciones de venta» | Label del campo en sheet |
|------------------|---------------------------------------------|---------------------------|
| `unidad` | **Presentaciones de unidades** | Presentación de unidades |
| `gramos` | **Presentaciones de gramos** | Presentación de gramos |
| `mililitros` | **Presentaciones de mililitros** | Presentación de mililitros |

**Catálogo del dropdown Presentación** (lista cerrada Fase 1; solo opciones del tipo activo)

| `base_unit_type` | Opciones (nombre en UI) | `conversion_factor` al seleccionar (= equivalencia en unidad base) |
|------------------|-------------------------|---------------------------------------------------------------------|
| `unidad` | Unidad · Sixpack · Docena · Caja | **1** · **6** · **12** · **24** (Caja editable tras seleccionar si el negocio usa otro tamaño) |
| `gramos` | Unidad · Gramos · Kilogramos · Toneladas | **1** · **1** · **1000** · **1_000_000** |
| `mililitros` | Mililitros · Litro · Galón | **1** · **1000** · **3785** (galón → ml; constante `kGallonToMilliliters` en código, documentar en MODULE_SPEC) |

- Al elegir una opción del dropdown, **prellenar** el factor de conversión con el valor de la tabla (equivalente a 1 unidad base).
- El usuario **puede editar** el factor después (ej. caja de 12 u.); la plantilla solo define el valor inicial.
- Sufijo del campo factor: **Unds** / **g** / **ml** según `base_unit_type`.
- Si cambia `base_unit_type` en el formulario padre con el sheet abierto: refrescar título, lista del dropdown y sufijo; vaciar selección si la plantilla no existe en el nuevo catálogo.

**Fase 3 (evolutivo):** plantillas adicionales o factores configurables por negocio (no repetir galón/tonelada si ya están en Fase 1).

### Atributos de variación

- Toggle **Venta de producto frío** + subtítulo «Habilita precio diferenciado para nevera» — **OFF por defecto**.
- Toggle **Venta al clima** + subtítulo «Habilita precio estándar de estantería» — **OFF por defecto**.
- Estado inicial del formulario nuevo: **ambos OFF** → modo precio único (alitas, tienda, etc.).

### Presentaciones de venta

- **Título de sección dinámico** según `base_unit_type` (tabla arriba: «Presentaciones de unidades», etc.).
- Lista de tarjetas + **+ AÑADIR** → abre bottom sheet (mismo título contextual en el sheet).
- Tarjeta refleja precios ya guardados en el borrador (los definidos al agregar/editar en el sheet).
- Campos de precio en tarjeta **respetan toggles** (ver arriba).
- Editar presentación: reabrir sheet con datos cargados (evolutivo Fase 1 si hay tiempo; mínimo agregar + eliminar).

### Calculadora de stock inicial (presentaciones + unidad base)

La calculadora **no usa filas fijas** (Sixpack/Caja/Kg por defecto). Solo depende de:

1. **`sale_presentations`** — qué presentaciones el usuario **agregó** en la sección anterior (una fila de entrada por cada presentación).
2. **`base_unit_type`** — cómo se **etiqueta** cada fila y el total (sufijo y copy).

```mermaid
flowchart LR
  pres[sale_presentations]
  base[base_unit_type]
  calc[Calculadora: N filas + total]
  pres --> calc
  base --> calc
```

**Filas (siempre)**

- **Una fila por presentación** configurada: etiqueta principal = **nombre** de la presentación (ej. Unidad, Sixpack, Kilogramo).
- Subtexto o hint en la fila: `×{conversion_factor} {sufijo}` donde sufijo = **Unds** | **g** | **ml** según `base_unit_type`.
- Input numérico: cantidad de **esa presentación** (cuántos sixpacks, cuántos kg, etc.).
- Al **añadir** o **eliminar** una presentación (+ AÑADIR / papelera), la calculadora **añade o quita** la fila al instante (mismo orden que la lista de tarjetas).

**Sin presentaciones:** no mostrar filas de cantidad; mensaje tipo «Agregue al menos una presentación de venta para calcular el inventario inicial» y total en **0** hasta que exista ≥1 presentación.

**Cálculo**

- `stock_units = Σ (cantidad_i × conversion_factor_i)` en la unidad base elegida.
- Ej. `unidad` + presentaciones [Unidad×1, Sixpack×6]: 10 sueltas + 2 sixpacks → `10×1 + 2×6 = 22` **UNIDADES BASE**.
- Ej. `gramos` + [Gramo×1, Kilogramo×1000]: 500 sueltos + 2 kg → `500 + 2000 = 2500` **GRAMOS BASE**.

**Bloque total (mockup)** — solo el **pie** depende de `base_unit_type`:

| `base_unit_type` | Subtítulo del total |
|------------------|---------------------|
| `unidad` | UNIDADES BASE |
| `gramos` | GRAMOS BASE |
| `mililitros` | MILILITROS BASE |

**Cambios en el formulario**

- Cambiar **unidad base** con presentaciones ya definidas: actualizar sufijos y subtítulo del total; mismas filas (mismos nombres y factores); opcional confirmación si las plantillas ya no coinciden con el tipo (MODULE_SPEC).
- Cambiar **factor** de una presentación en su tarjeta/sheet: recalcular total sin perder cantidades ingresadas en la calculadora.

---

## Bottom sheet — `Agregar Presentación`

### Parte superior (`botton_sheet_desing.png`)

1. **Presentación** — dropdown solo con el catálogo del `base_unit_type` activo (sin mezclar sixpack con litro, etc.). Label del campo según tabla (ej. «Presentación de unidades»).
2. **Factor de conversión** — entero + sufijo (**Unds** / **g** / **ml**). Al seleccionar presentación en (1), **autocompletar** con el factor de la tabla (equivalencia en unidad base); editable por el usuario.
3. **MARGEN FRÍA (%)** / **MARGEN CLIMA (%)** — solo según toggles del padre (modo único: un solo **Margen (%)**).
4. **DYNAMIC PRICING** — tarjetas de precio de venta:
   - **Sugerido desde margen %** usando `costo_presentacion` calculado (ver fórmulas).
   - **Entrada manual** del precio por el usuario (recalcula MARGEN EST. % y margen prom. COP).
   - **PRECIO VENTA FRÍA** (icono nieve) — si `sellCold`.
   - **PRECIO VENTA AL CLIMA** (icono sol) — si `sellAmbient`.
   - En cada tarjeta, pie **MARGEN EST.** en **%** (estimado por canal; coherente con mockup superior).

### Parte inferior al hacer scroll (`botton_shett_scroll.png`)

Bloque resumen (fondo azul claro) **antes** de los botones:

| Etiqueta | Tipo | Regla |
|----------|------|--------|
| **Costo por Presentación** | COP (**solo lectura / calculado**) | `cost_per_base_unit_cop × conversion_factor` del borrador actual. Si no hay costo en pantalla principal, mostrar «—» o 0 y deshabilitar sugerencias por margen hasta que exista costo base. Siempre etiqueta **(Calculado)**. |
| **Margen de Ganancia Prom.** | **COP (número)** | **No porcentaje.** Promedio en pesos del margen bruto por canal **activo**: ver fórmula abajo |

Icono tendencia (↗) opcional si margen prom. > 0.

**Botones:** `+ Agregar Presentación` (primario) · `Cancelar` (outline).

### Fórmulas de pricing (dominio / `presentation_pricing_utils.dart`)

**Costo (producto + presentación)**

- En **pantalla principal:** el usuario captura `cost_per_base_unit_cop` (costo de **1** unidad base: 1 und, 1 g o 1 ml).
- **No** se captura costo en el bottom sheet.
- Por presentación (en sheet o al guardar):  
  `costo_presentacion_cop = cost_per_base_unit_cop × conversion_factor`  
  Ej.: costo $2.000/unidad × sixpack ×6 → costo presentación $12.000.

**Precio de venta (por canal o modo único)**

Reutilizar margen bruto sobre precio (`ProductModel.suggestedPriceFromCostAndMarginPercent`):

- Si el usuario edita **margen %** → `precio_venta = roundSuggested(costo_presentacion_cop, margen_% )`.
- Si el usuario edita **precio venta** manualmente → usar ese valor; `margen_est_%` y `margen_est_cop = precio_venta - costo_presentacion_cop`.
- **Margen de Ganancia Prom. (COP)** en scroll = promedio de `margen_est_cop` en canales activos con precio > 0.

**Reactividad en el formulario**

- Cambio de `cost_per_base_unit_cop` en principal → recalcular costo por presentación en sheet abierto y **opcionalmente** refrescar precios sugeridos en tarjetas ya agregadas (solo si el precio no fue fijado manualmente; flag `price_is_manual` por canal en borrador).
- Cambio de `conversion_factor` o plantilla en sheet → actualizar **Costo por Presentación** en el resumen scroll y recalcular sugerencias.

Bidireccionalidad Fase 1:

- **Margen %** → precio sugerido.
- **Precio manual** → margen EST. % y margen prom. COP.

---

## Modelo de datos (Firestore `products`)

### Producto

| Campo | Tipo |
|-------|------|
| `description` | string? |
| `category_id` | string | Uno de los 10 ids del catálogo; default `otros` en alta nueva |
| `category_other_label` | string? | Obligatorio si `category_id == otros`; null en cualquier otro caso |
| `base_unit_type` | string | `unidad` \| `gramos` \| `mililitros`; default `unidad` |
| `sell_cold` | bool (default false) |
| `sell_ambient` | bool (default false) |
| `pricing_mode` | string | `single` \| `cold_only` \| `ambient_only` \| `dual` |
| `cost_per_base_unit_cop` | int? | Capturado en **pantalla principal**; costo de 1 unidad base. Legacy: derivar de `costPerBoxCOP / effectiveUnitsPerBox` si aplica |
| `sale_presentations` | array |
| `stock_units` | int |

### `sale_presentations[]`

```json
{
  "id": "stable-id",
  "name": "Sixpack",
  "conversion_factor": 6,
  "price_single_cop": 18500,
  "margin_single_percent": 28,
  "margin_cold_percent": null,
  "margin_ambient_percent": null,
  "price_cold_cop": null,
  "price_ambient_cop": null
}
```

(Ejemplo modo único; en dual, `price_single_*` null y precios/márgenes por canal.)

- **`costo_presentacion_cop` no se persiste** en Firestore; se calcula en lectura/UI con `cost_per_base_unit_cop × conversion_factor` (opcional cache en borrador del formulario).

- `sell_cold` / `sell_ambient` en producto (default **false**).
- `pricing_mode` derivado: `single` | `cold_only` | `ambient_only` | `dual`.
- Campos por temperatura solo si el toggle correspondiente está ON al guardar.
- Al guardar: ≥1 presentación; en modo único `price_single_cop > 0`; en otros modos cada canal activo con precio > 0.

### Legacy

Sin `sale_presentations` → derivar lista + `sell_cold/ambient = true` desde `prices` + `unitsPerBox`.

---

## Fases

### Fase 1 — Mockups completos (incluye pricing del sheet)

- UI `principal_page` + sheet + toggles + calculadora stock/ganancias — **✅** ver [`UI_IMPLEMENTACION.md`](UI_IMPLEMENTACION.md).
- Persistencia Firestore alta/edición + `price_is_manual` + rutas — **✅** ver [`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md).
- Integración **venta / compra / fiado** con `sale_presentations` — **✅** (ver [`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md)).
- **Cierre P1:** historial compra UI, vista previa compra configurable, test E2E venta, **filtro por categoría en historial ventas**.
- Migración lectura legacy sin `pricing_mode`.
- `docs/modulo_productos/MODULE_SPEC.md`.

### Fase 2 — Categorías editables y costo desde compras

- CRUD de categorías.
- Sincronizar / actualizar `cost_per_base_unit_cop` desde **promedio ponderado** al comprar (evolutivo del `costPerBoxCOP` actual).
- Presets opcionales al elegir categoría.

### Fase 3 — Ampliaciones

- Más plantillas o factores editables a nivel negocio; promedio ponderado y compras plenos en gramos/ml.

### Fase 4 — Presentaciones libres y presets por rubro

---

## Criterios de aceptación (visibilidad + scroll)

- **Ambos toggles OFF (default):** un solo Precio y un solo Margen (%) en tarjeta y sheet; Dynamic Pricing sin labels fría/clima; venta sin paso temperatura.
- **Solo clima ON:** campos etiquetados clima; sin campos fría.
- **Solo frío ON:** campos etiquetados fría; sin campos clima.
- **Ambos ON:** dos precios/márgenes etiquetados; venta con paso temperatura.
- Scroll: **Margen de Ganancia Prom.** en **COP**, no porcentaje.
- Alitas: toggles por defecto OFF, presentación Unidad ×1, descripción opcional.
- Cerveza legacy migrada: toggles ON (dual) si tenía precios fría y clima.
- Categoría **Otros**: input visible y obligatorio; guardar `category_other_label`; al elegir otra categoría, limpiar campo y no guardar el texto libre.
- Calculadora: solo filas de presentaciones agregadas; total en Unds/g/ml según unidad base; vacía si no hay presentaciones.
- Dropdown presentación: catálogo correcto por unidad base; factor se prellena (1, 6, 12, 1000, 3785…); títulos «Presentaciones de unidades/gramos/mililitros».

---

## Estado de implementación UI

**Última revisión:** 2026-05-21. Detalle en [`UI_IMPLEMENTACION.md`](UI_IMPLEMENTACION.md) y reglas en [`MODULE_SPEC.md`](MODULE_SPEC.md).

### Pantalla principal (`principal_page.png`)

| Sección | Widget | Estado |
|---------|--------|--------|
| Datos básicos | `BasicDataCard` | ✅ Catálogo 10 + Otros; unidad base; costo referido a + COP; unidades/caja (costo); hint base |
| Atributos de variación | `VariationAttributesCard` | ✅ Toggles → `pricingUiMode` |
| Presentaciones | `ListPresentationCard` + `SalesPresentationCard` | ✅ Título dinámico; filas conversión/costo/precios; eliminar |
| Calculadora de stock | `CalculateStockCard` | ✅ Filas por `presentations`; total `Σ(qty×factor)` |
| Ganancias | `PresentationProfitsCard` | ✅ Informativa; card por presentación; columnas + tooltips % |

Pantalla: [`create_product_page.dart`](../../lib/modules/inventory/products/pages/create_product_page.dart) — `GetView<ProductConfigureController>`, 5 secciones `ExpandableSectionCard`, guardar con validación (sin Firestore).

Navegación actual: [`inventory_page.dart`](../../lib/modules/inventory/pages/inventory_page.dart) → `Get.to(CreateProductPage(), binding: CreateProductBinding())`.

### Bottom sheet

| Requisito | Estado |
|-----------|--------|
| Catálogo por `base_unit_type` + caja con `unitsPerBox` | ✅ |
| Primera plantilla seleccionada al abrir | ✅ |
| Factor editable + precios sugeridos | ✅ |
| `addPresentationFromDraft` en controller | ✅ |
| Editar presentación existente | ✅ Lápiz en tarjeta → sheet con datos cargados |

### Modos de precio (UI)

| Modo | Sheet | Tarjeta lista |
|------|-------|---------------|
| `single` | ✅ | ✅ Precio venta |
| `coldOnly` / `ambientOnly` / `dual` | ✅ | ✅ |

### Criterios de aceptación — seguimiento UI

| Criterio | Estado |
|----------|--------|
| Toggles OFF → un precio en sheet y tarjeta | ✅ |
| Margen prom. en COP (sheet) | ✅ |
| Calculadora por presentaciones agregadas | ✅ |
| Dropdown + factor por unidad base | ✅ |
| Categoría Otros obligatoria (validación) | ✅ |
| Costo caja 67.000 → costo present. coherente (2 dec. base) | ✅ |

---

## Siguiente paso (Fase 1)

**Estado detallado (hecho + pendiente):** [`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md)

### Completado (2026-05-21)

- Persistencia Firestore **alta y edición** (`ConfigurableProductMapper`, `saveProduct` con `id`, `fetchProductById`).
- Rutas `CONFIGURE_PRODUCT` / `CONFIGURE_PRODUCT_EDIT` + `openConfigureProductPage`.
- **`price_is_manual`** por canal; recálculo selectivo al cambiar costo base.
- Referencia de costo (`cost_reference_template_id`, `cost_reference_input_cop`).
- Tests: `test/configurable_product_save_fake_firestore_test.dart` (3 casos).

### Pendiente prioritario al retomar

1. **Integración venta:** `add_sale_line_sheet` / `presentation_body` leen `product.salePresentations` y `pricing_mode` (productos legacy sin cambios).
2. **UX:** `LayoutService` en `CreateProductPage`; sheet con `RoundedDraggableSheetShell` (opcional).
3. **Evolutivo:** compra/fiado por presentaciones; persistir cantidades por fila en calculadora si se requiere edición fiel del desglose de stock.

---

## Archivos clave

### Implementado

| Área | Rutas |
|------|-------|
| Módulo UI | [`lib/modules/inventory/products/`](../../lib/modules/inventory/products/) |
| Controller | `controllers/product_configure_controller.dart` |
| Navegación | `navigation/configure_product_navigation.dart` |
| Mapper / modelo | `data/mappers/configurable_product_mapper.dart`, `data/models/inventory/product_model.dart` |
| Core catálogos | `lib/core/catalog/` |
| Pricing | `lib/core/utils/products/presentation_*_utils.dart` |
| Rutas | `lib/core/routes/app_pages.dart` (`CONFIGURE_PRODUCT*`) |
| Tests | `test/configurable_product_save_fake_firestore_test.dart`, `test/presentation_pricing_utils_test.dart` |

### Pendiente Fase 1

Ver lista priorizada en [`ESTADO_Y_PENDIENTES.md`](ESTADO_Y_PENDIENTES.md). Fase 1 operativa: **venta, compra y fiado** con `sale_presentations`. **Siguiente oleada (P1):** historial compra, vista previa compra configurable, test E2E venta, **filtro categoría historial ventas**, pulido UX.

---

## Qué NO es Fase 1

- Presentaciones avanzadas kg/L/galón (Fase 3).
- Catálogo global de presentaciones en Firestore.
- Cambiar `payment_splits` o reportes.
