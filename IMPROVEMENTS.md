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

### Módulo de Autenticación (Acceso Seguro) 🔐
- [ ] Configurar Firebase Auth en el proyecto (Email/Password).
- [ ] Crear `lib/data/services/auth_service.dart` para login, registro y logout.
- [ ] Crear `lib/data/repositories/auth_repository.dart` para gestión de sesión.
- [ ] Implementar `lib/modules/auth/controllers/auth_controller.dart`.
- [ ] Diseñar `lib/modules/auth/pages/login_page.dart` (UI limpia y profesional).
- [ ] Crear `lib/core/middleware/auth_middleware.dart` para proteger rutas de la app.
- [ ] Implementar persistencia de sesión (Auto-login al abrir la app).
- [ ] Vincular el `userId` en los documentos de `sales` y `purchases` para auditoría.

### Inteligencia de Costos y Precios 💰
- [ ] Agregar campos `costPerBox`, `costPerUnit`, `targetMargin` a `ProductoModel`.
- [ ] Crear `lib/modules/inventory/controllers/product_form_controller.dart` con lógica de cálculo.
- [ ] Crear `lib/modules/inventory/pages/product_form_page.dart` con secciones de Inventario y Análisis de Costos.
- [ ] Implementar sugerencia de precio: `(costPerUnit * (1 + targetMargin / 100))`.
- [ ] Validar y actualizar cálculos en tiempo real (reactive).
- [ ] Mostrar desglose de stock (Cajas, Sixpacks, Unidades) con totalizador.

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

### Modulo de control de caja y cuentas bancarias (tercera prioridad)
- [ ] Crear colección `financial_accounts` en Firebase para saldos.
- [ ] Agregar campo `paymentMethod` a `SaleModel` (efectivo/transferencia).
- [ ] Actualizar `lib/data/models/sales_models.dart` con método de pago.
- [ ] Crear `lib/data/models/financial_account_model.dart` para cuentas financieras.
- [ ] Crear `lib/data/services/financial_service.dart` para gestión de saldos.
- [ ] Actualizar `lib/data/services/sales_firestore_service.dart` para registrar pagos.
- [ ] Modificar `lib/modules/sales/controllers/sales_controller.dart` para seleccionar método de pago.
- [ ] Actualizar UI de confirmación de venta con selector de pago.
- [ ] Crear `lib/modules/home/controllers/financial_controller.dart` para dashboard.
- [ ] Actualizar `lib/modules/home/pages/home_page.dart` con sección financiera.
- [ ] Implementar actualización automática de saldos al confirmar ventas.

## Prioridad media

### Anulación de ventas (reversión de stock)
- [ ] Agregar opción de anulación en `history_sales_page`.
- [ ] Crear método en servicio de ventas: `cancelSale(String saleId, String reason)`.
- [ ] Ejecutar en transacción:
  - validar que la venta no esté anulada;
  - restaurar `stockUnits` usando `units_deducted` de cada detalle;
  - actualizar estado de venta a `cancelled`.
- [ ] Guardar metadatos de auditoría (`cancelledAt`, `cancelReason`, `cancelledBy`).
- [ ] Mostrar badge "ANULADA" en historial y excluir de cierre de caja por defecto.

### Reportes de utilidad neta
- [ ] Incorporar costo unitario de compra por producto/lote.
- [ ] Registrar costo aplicado en cada detalle de venta.
- [ ] Calcular utilidad por venta y acumulada por periodo.
- [ ] Crear reporte: ventas, costos, utilidad neta, margen porcentual.
- [ ] Agregar filtros por fecha y categoria de producto.

## Prioridad baja (Largo Plazo)

### Fase 3: Dashboard, Exportaciones y Roles 📊
- [ ] Crear Dashboard Ejecutivo con top de productos más vendidos.
- [ ] Implementar visualización de rotación de stock.
- [ ] Agregar exportación de reportes a PDF.
- [ ] Implementar generación de cierres de caja en CSV.
- [ ] Crear sistema de Roles (Dueño vs Ayudante).
- [ ] Dueño: acceso total a configuración, reportes y auditoría.
- [ ] Ayudante: solo acceso a ventas y consulta de inventario.
- [ ] Documentar flujo de cierre de caja y conciliación.

### Testing y Optimización
- [ ] Pruebas unitarias de movimientos de stock (venta/compra/anulación).
- [ ] Pruebas de regresión para formato de moneda `.toCOP`.
- [ ] Mejorar performance de consultas históricas con índices compuestos.
- [ ] Validar atomicidad de transacciones críticas en Firestore.

## Mejoras de arquitectura sugeridas
- [ ] Mantener `FirebaseService` como base de infraestructura (sin logica de negocio).
- [ ] Seguir moviendo reglas reutilizables a `core/services`.
- [ ] Definir contratos de repositorio por caso de uso (interfaces).
- [ ] Preparar `use_cases` para operaciones criticas de dominio.
