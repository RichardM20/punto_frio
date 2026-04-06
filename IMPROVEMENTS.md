# IMPROVEMENTS - Backlog tecnico y funcional

## Prioridad alta

### Manejo de errores avanzado
- [ ] Implementar `AppFailure` base y subtipos por dominio.
- [ ] Crear mapper de excepciones Firestore/Firebase -> `AppFailure`.
- [ ] Unificar estrategia `try-catch` en servicios y repositorios.
- [ ] Crear helper en `core` para transformar `AppFailure` en mensaje de UI.
- [ ] Agregar logging estructurado para errores criticos.
- [ ] Crear `lib/core/errors/app_failure.dart`.
- [ ] Crear `lib/core/errors/failure_mapper.dart`.
- [ ] Actualizar `lib/data/services/sales_firestore_service.dart` para lanzar `AppFailure`.
- [ ] Actualizar `lib/data/services/purchase_firestore_service.dart` para lanzar `AppFailure`.
- [ ] Actualizar `lib/data/services/product_firestore_service.dart` para lanzar `AppFailure`.
- [ ] Ajustar `lib/core/widgets/custom_snackbars.dart` para mensajes por tipo de falla.
- [ ] Ajustar `lib/modules/**/controllers/*.dart` para manejo uniforme de errores.

### Modulo de deudas/fiados (segunda prioridad)
- [ ] Crear colecciones: `customers`, `debts`, `debt_payments`.
- [ ] Asociar cliente opcional al confirmar venta.
- [ ] Guardar saldo inicial cuando la venta sea fiada.
- [ ] Implementar vista de cartera por cliente.
- [ ] Permitir registrar abonos parciales y recalcular saldo.
- [ ] Crear `lib/data/models/customer_model.dart` con `fromFirestore/toFirestore`.
- [ ] Crear `lib/data/models/debt_model.dart` con `fromFirestore/toFirestore`.
- [ ] Crear `lib/data/models/debt_payment_model.dart` con `fromFirestore/toFirestore`.
- [ ] Crear `lib/data/services/debt_firestore_service.dart`.
- [ ] Crear `lib/data/repositories/debt_repository.dart`.
- [ ] Registrar dependencias en `lib/core/bindings.dart`.
- [ ] Crear `lib/modules/debts/controllers/debts_controller.dart`.
- [ ] Crear/actualizar `lib/modules/debts/pages/debts_page.dart`.
- [ ] Integrar opcion contado/fiado en `lib/modules/sales/controllers/sales_controller.dart`.

### Anulacion de ventas (reversion de stock)
- [ ] Agregar opcion de anulacion en `history_sales_page`.
- [ ] Crear metodo en servicio de ventas: `cancelSale(String saleId, String reason)`.
- [ ] Ejecutar en transaccion:
  - validar que la venta no este anulada;
  - restaurar `stockUnits` usando `units_deducted` de cada detalle;
  - actualizar estado de venta a `cancelled`.
- [ ] Guardar metadatos de auditoria (`cancelledAt`, `cancelReason`, `cancelledBy`).
- [ ] Mostrar badge "ANULADA" en historial y excluir de cierre de caja por defecto.

## Prioridad media

### Reportes de utilidad neta
- [ ] Incorporar costo unitario de compra por producto/lote.
- [ ] Registrar costo aplicado en cada detalle de venta.
- [ ] Calcular utilidad por venta y acumulada por periodo.
- [ ] Crear reporte: ventas, costos, utilidad neta, margen porcentual.
- [ ] Agregar filtros por fecha y categoria de producto.

## Prioridad baja
- [ ] Pruebas unitarias de movimientos de stock (venta/compra/anulacion).
- [ ] Pruebas de regresion para formato de moneda `.toCOP`.
- [ ] Mejorar performance de consultas historicas con indices compuestos.
- [ ] Documentar flujo de cierre de caja y conciliacion.

## Mejoras de arquitectura sugeridas
- [ ] Mantener `FirebaseService` como base de infraestructura (sin logica de negocio).
- [ ] Seguir moviendo reglas reutilizables a `core/services`.
- [ ] Definir contratos de repositorio por caso de uso (interfaces).
- [ ] Preparar `use_cases` para operaciones criticas de dominio.
