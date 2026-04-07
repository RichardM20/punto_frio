# ROADMAP - Punto Frío Donde Angel

## Objetivo
Evolucionar la aplicación de inventario y ventas hacia una plataforma más robusta de operación diaria, control financiero y trazabilidad de movimientos de stock, con inteligencia de márgenes de utilidad.

---

## Fase 1 - Confiabilidad Operativa y Finanzas Base (Corto Plazo)

### 0) Módulo de Autenticación (Prioridad Cero) 🔐
* **Firebase Auth:** Inicio de sesión con correo y contraseña.
* **Persistencia:** Gestión de estado de sesión para evitar logueos repetitivos.
* **Seguridad:** Middleware para proteger rutas y asegurar que solo el dueño acceda a los datos.
* **Auditoría:** Vincular cada registro (venta/compra) al `uid` del usuario activo.

### 1) Manejo de Errores Avanzado (Prioridad 1) ⚠️
* Estandarizar `try-catch` con mapeo a `AppFailure` (Network, Auth, Stock, etc.).
* Unificar mensajes de UI mediante `CustomSnackbars` y un `FailureMapper`.

### 2) Inteligencia de Costos y Precios (Prioridad 2) 💰
* **Registro de Costos:** Campo para ingresar el "Costo por Caja" al crear productos.
* **Calculadora de Margen:** - Cálculo automático de costo por unidad (`costo_caja / 24`).
  - Sugerencia de precio de venta basado en porcentaje de utilidad deseado.
* **Visualización de Stock:** Desglose por Cajas, Sixpacks y Unidades con totalizador reactivo.

### 3) Control de Caja y Cuentas Bancarias (Prioridad 3.5) 💰
* **Registro de Pagos:** Al confirmar venta, seleccionar método de pago (Efectivo/Transferencia).
* **Control de Flujo:** Actualización automática de saldos por método de pago.
* **Dashboard Financiero:** Visualización en tiempo real de efectivo disponible y saldo bancario.
* **Conciliación:** Seguimiento de ingresos por método de pago para cierre de caja.

---

## Plan Técnico Inmediato (Por Archivo)

### A. Gestión de Productos e Inventario
- `lib/data/models/product_model.dart`
  - Campos: `costPerBox`, `costPerUnit`, `targetMargin`.
- `lib/modules/inventory/controllers/product_form_controller.dart`
  - Lógica para calcular `totalUnits` (`boxes*24 + six*6 + units`).
  - Lógica para sugerir precio: `(costPerUnit * (1 + margin / 100))`.
- `lib/modules/inventory/pages/product_form_page.dart`
  - Sección de "Inventario Físico" (3 inputs).
  - Sección de "Análisis de Costos" (Costo caja + % Utilidad).

### B. Seguridad y Auth
- `lib/core/middleware/auth_middleware.dart`
  - Portero de rutas para redirección inteligente entre Login y Home.
- `lib/data/repositories/auth_repository.dart`
  - Manejo de login y registro con mapeo de errores en español.

---

## Fase 2 - Expansiones Funcionales (Mediano Plazo)

### 4) Anulación de Ventas con Reversión de Stock
* Flujo transaccional: Marcar venta como `cancelled` y devolver automáticamente las unidades al inventario físico.
* Registro de motivo de anulación y auditoría (`cancelledBy`).

### 5) Reportes de Utilidad Neta 📈
* Cálculo automático: `Utilidad = (Precio Venta - Costo Unitario) * Cantidad`.
* Reportes diarios y semanales de ganancia real después de costos.

---

## Fase 3 - Escalabilidad y Analítica (Largo Plazo)
* **Dashboard Ejecutivo:** Top de productos más vendidos y rotación de stock.
* **Exportaciones:** Generación de cierres de caja en PDF o CSV.
* **Roles:** Diferenciación entre Dueño (acceso total) y Ayudante (solo ventas).

---

## Criterios de Aceptación Globales
- **Automatización:** La app debe calcular el stock total y el precio sugerido en tiempo real mientras se escribe.
- **Atomicidad:** Las operaciones que afectan inventario (ventas/anulaciones) deben ser atómicas (Firebase Transactions).
- **UX:** Formatos de moneda siempre en COP y teclados numéricos optimizados.