# Roadmap: Modulo de Inteligencia Financiera (Estadisticas)

## Objetivo
Dar visibilidad inmediata de la rentabilidad real del negocio por periodo (dia/semana/mes), separando claramente ventas, costos de mercancia y gastos operativos, con capacidad de analisis por producto y por cuenta de ingreso.

## 1) KPIs de Visibilidad Inmediata (Dashboard Principal)
El dashboard debe abrir con 4 tarjetas principales para el periodo seleccionado:

- **Ventas Brutas:** total de dinero recibido por ventas, sin descuentos de costos ni gastos.
- **Costos de Mercancia (CMV):** suma del costo de compra de los productos efectivamente vendidos en el periodo.
- **Utilidad Bruta:** `Ventas Brutas - CMV`.
- **Utilidad Neta (Real):** `Utilidad Bruta - Gastos Operativos`.

### Reglas de calculo de KPIs
- El CMV se calcula por linea vendida usando el costo unitario vigente del producto al momento de la venta.
- La utilidad bruta y neta siempre se recalculan al cambiar filtros de fecha.
- Los indicadores deben responder al mismo rango de fechas para evitar inconsistencias visuales.

## 2) Gestion de Gastos Operativos (Costos Adicionales)
Se debe incluir un flujo para registrar gastos no asociados a compra de inventario:

- Servicios (luz/energia enfriadores).
- Transporte y fletes.
- Mantenimiento de neveras.
- Hielo e insumos desechables.
- Otros gastos operativos.

### Reglas de negocio para gastos
- Cada gasto debe guardar: `id, descripcion, monto, categoria, fecha, userId`.
- Los gastos operativos se restan de la utilidad bruta del periodo seleccionado para obtener la utilidad neta.
- Los gastos deben poder filtrarse por fecha y categoria.

## 3) Analisis de Rotacion y Ventas
El modulo debe responder no solo cuanto se vende, sino que productos mueven volumen y cuales dejan mejor margen:

- **Top 5 productos mas vendidos:** por cantidad (volumen).
- **Top 5 productos mas rentables:** por utilidad total generada o margen acumulado.
- **Detalle de precios vendidos:** tabla/listado con `producto, costo promedio, precio de venta promedio, margen`.

### Objetivo del detalle de precios
- Detectar productos vendidos frecuentemente con margen bajo.
- Identificar casos donde se vende cerca de costo (o por debajo) para tomar decisiones de precio.

## 4) Visibilidad de Metodos de Pago y Cuentas
El usuario debe saber donde esta entrando el dinero:

- **Resumen por cuenta:** total recibido en Bancolombia, Nequi y Efectivo (Caja).
- **Conciliacion:** vista para comparar lo registrado en la app vs lo disponible en caja o banco.

### Reglas de consistencia
- Toda venta debe registrar metodo de pago/cuenta de destino.
- Los totales por cuenta deben agregarse sobre el mismo rango de fechas seleccionado.

## 5) Filtros Dinamicos e Inteligentes
Se deben ofrecer filtros rapidos para analisis diario y mensual:

- Hoy
- Ayer
- Esta semana
- Este mes
- Mes anterior

### Comparativa (opcional, recomendada)
- Mostrar indicadores comparativos del tipo: "Este mes vendiste X% mas que el mes pasado".
- Aplicar comparativa al menos sobre ventas brutas; idealmente extender a utilidad neta.

## Entidades Minimas Sugeridas
- **OperationalExpenseModel:** `id, description, amount, category, date, userId`.
- **FinancialKpiSummary:** `grossSales, cogs, grossProfit, netProfit`.
- **ProductPerformanceSummary:** `productId, productName, unitsSold, avgCost, avgSalePrice, totalMargin`.
- **AccountIncomeSummary:** `accountId/accountType, totalIncome`.

## Reglas de negocio transversales
- **BR-01:** Las deudas no pagadas NO cuentan como ventas brutas hasta liquidacion.
- **BR-02:** Todos los widgets del dashboard deben sincronizarse con el mismo filtro activo.
- **BR-03:** Ningun gasto operativo se suma al CMV; se descuenta despues de utilidad bruta.
- **BR-04:** La conciliacion debe usar exactamente las transacciones del periodo filtrado.