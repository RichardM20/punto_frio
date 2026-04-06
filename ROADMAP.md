# ROADMAP - Punto Frio Donde Angel
## Objetivo
Evolucionar la aplicacion de inventario y ventas hacia una plataforma mas robusta de operacion diaria, control financiero y trazabilidad de movimientos de stock.
## Fase 1 - Confiabilidad operativa (corto plazo)
### 1) Manejo de errores avanzado (primera prioridad)
- Estandarizar `try-catch` en services/repositorios con mapeo a errores de dominio.
- Definir tipos de error:
  - `NetworkFailure`
  - `PermissionFailure`
  - `ValidationFailure`
  - `StockFailure`
  - `UnknownFailure`
- Unificar mensajes de UI mediante helper de errores en `core`.
### 2) Modulo de deudas/fiados (segunda prioridad)
- Crear entidad `Customer` y entidad `Debt`.
- Permitir venta al contado o fiado al confirmar venta.
- Registrar abonos y saldo pendiente.
- Alertas de clientes con mora y resumen por cliente.

## Plan tecnico inmediato (por archivo)

### A. Manejo de errores avanzado (P1)
- `lib/core/errors/app_failure.dart`
  - Crear jerarquia base `AppFailure` y subtipos de dominio.
- `lib/core/errors/failure_mapper.dart`
  - Mapear `FirebaseException`/errores genericos a `AppFailure`.
- `lib/core/services/services.dart`
  - Exportar utilidades de errores para uso transversal.
- `lib/data/services/*.dart`
  - Reemplazar `throw Exception(...)` por `throw AppFailure...`.
  - Estandarizar `try-catch` con mapper.
- `lib/data/repositories/*.dart`
  - Propagar `AppFailure` sin perder contexto.
- `lib/core/widgets/custom_snackbars.dart`
  - Agregar helper para mostrar mensajes segun tipo de `AppFailure`.
- `lib/modules/**/controllers/*.dart`
  - Consumir mensajes estandarizados al capturar errores.

### B. Modulo de deudas/fiados (P2)
- `lib/data/models/customer_model.dart`
  - Modelo cliente con `factory fromFirestore` y `toFirestore`.
- `lib/data/models/debt_model.dart`
  - Modelo deuda con estado, saldo, fecha y referencia a venta.
- `lib/data/models/debt_payment_model.dart`
  - Modelo para abonos parciales.
- `lib/data/services/debt_firestore_service.dart`
  - CRUD de clientes, deudas y pagos.
- `lib/data/repositories/debt_repository.dart`
  - Casos de uso: crear deuda, registrar abono, consultar cartera.
- `lib/core/bindings.dart`
  - Inyectar service/repository/controlador de deudas.
- `lib/modules/debts/controllers/debts_controller.dart`
  - Estado reactivo de cartera y operaciones de pago.
- `lib/modules/debts/pages/debts_page.dart`
  - Pantalla de listado por cliente y estado de deuda.
- `lib/modules/sales/controllers/sales_controller.dart`
  - Permitir confirmar venta en modo contado o fiado.
- `lib/modules/sales/pages/*`
  - Captura opcional de cliente al cerrar venta.

## Fase 2 - Expansiones funcionales (mediano plazo)
### 3) Anulacion de ventas con reversion de stock
- Implementar accion de "Anular venta" desde historial.
- Crear flujo transaccional que:
  - marque la venta como anulada (`status: cancelled`, `cancelledAt`, `cancelledBy`);
  - registre motivo de anulacion;
  - revierta `stockUnits` por cada item usando `units_deducted`.
- Evitar doble anulacion con validacion de estado.
- Registrar auditoria en subcoleccion `sales/{id}/events`.
### 4) Reportes de utilidad neta
- Modelar costo promedio por producto y trazabilidad de compras.
- Calcular:
  - ingreso bruto por venta;
  - costo de mercancia vendida;
  - utilidad neta = ventas - costos.
- Incluir reportes diarios, semanales y mensuales.
## Fase 3 - Escalabilidad y analitica (largo plazo)
- Dashboard ejecutivo (top productos, rotacion, margen).
- Exportaciones (CSV/PDF) para cierre de caja y utilidad.
- Preparar reglas de seguridad Firestore por rol.
## Criterios de aceptacion globales
- Ningun controlador con acceso directo a Firestore.
- Todo movimiento de inventario en unidades fisicas (`stockUnits`).
- Operaciones criticas (venta, compra, anulacion) ejecutadas de forma atomica.
- Errores con trazabilidad tecnica y mensaje entendible para usuario final.
