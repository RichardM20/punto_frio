# inventario productos

Aplicacion Flutter para gestion de inventario y ventas de bebidas.

## Documentacion principal

- **Todo el contexto del producto, arquitectura, estado y backlog:** `PROJECT_CONTEXT.md` (documento unico; mantenerlo actualizado).

## Guia rapida de estilo documental

- Usar encabezados de seccion en MAYUSCULAS con emoji (ejemplo: `## 🏗️ STACK Y ARQUITECTURA`).
- Mantener separadores `---` entre bloques principales para mejorar escaneo visual.
- Usar listas con `-` y texto corto, accionable y consistente.

## Esencia funcional (resumen rapido)

- Registro y edicion de productos.
- Inventario con desglose por caja/sixpack/unidad y alerta de reabastecer segun umbral (`ProductModel`).
- Venta con deduccion de inventario, descuento por venta y acreditacion en cuenta financiera.
- **Historial de ventas:** listado por dia calendario, selector de fecha, detalle en bottom sheet (`HistoryPage`).
- **Compras / surtido:** registro con costo, debito de cuenta y entrada de stock; **historial de compras** con el mismo patron de filtro por dia y detalle en bottom sheet (`PurchaseHistoryPage`).
- App en **espanol:** `initializeDateFormatting('es')`, `flutter_localizations` y delegates en `main.dart` (date picker y `DateFormat`).

Detalle de arquitectura, backlog y archivos: **`PROJECT_CONTEXT.md`**.
