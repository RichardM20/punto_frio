# Requerimiento funcional: Modulo de Deudores (Fiados)
## Proyecto inventario productos

## 1. Objetivo
Permitir registrar fiados por cliente/deudor, descontar inventario en el momento en que se crea la deuda, gestionar abonos parciales o pago completo por cuenta financiera, y convertir automaticamente la deuda en venta cuando el saldo pendiente llegue a cero.

## 2. Alcance funcional
- Crear y administrar deudores (fiadores/clientes a credito).
- Crear deudas con productos, cantidades, presentacion y precio pactado por linea.
- Descontar inventario (`stockUnits`) al confirmar la deuda.
- Registrar abonos vinculados a metodo de pago y cuenta financiera.
- Sumar cada abono a `financial_accounts.current_balance` de la cuenta seleccionada.
- Cerrar la deuda al completar el total y registrar la venta final en `sales`.

## 3. Reglas de negocio obligatorias

### RN-01: Precio pactado por producto fiado
Al agregar un producto al fiado se debe capturar:
1. Producto.
2. Presentacion (`unit`, `sixpack`, `box`) y temperatura si aplica.
3. Cantidad.
4. Precio pactado de venta por linea (editable y persistido como valor historico).

El total de la deuda se calcula con la suma de todas las lineas pactadas.

### RN-02: Descuento de inventario al crear deuda
Cuando se confirma la creacion de la deuda:
- El sistema ejecuta una transaccion atomica para:
  - crear/actualizar el documento de deuda;
  - guardar las lineas fiadas;
  - descontar `stockUnits` por cada producto (segun multiplicador 1/6/24).
- Si una linea no tiene stock suficiente, la transaccion debe fallar y no persistir cambios parciales.

### RN-03: Registro de abonos y afectacion de caja/banco
Cada abono debe guardar:
- monto abonado;
- metodo de pago;
- cuenta financiera destino (`financial_account_id`, nombre/tipo snapshot);
- fecha y usuario que registra.

Al guardar el abono:
- se reduce el saldo pendiente de la deuda;
- se incrementa `current_balance` de la cuenta financiera seleccionada en el mismo flujo transaccional.

### RN-04: Cierre de deuda y conversion a venta
Cuando el saldo pendiente de la deuda sea `0`:
1. La deuda cambia a estado `paid`/`closed`.
2. Se genera automaticamente un documento en `sales` con:
   - total vendido igual al total fiado pactado;
   - lineas de productos originalmente fiados;
   - metodos de pago consolidados desde los abonos (idealmente como `payment_splits`).
3. La deuda conserva trazabilidad historica (no se elimina).

### RN-05: Integridad y trazabilidad
- Toda deuda debe exponer: `totalAmount`, `paidAmount`, `remainingAmount`, estado y fechas clave.
- Debe existir historial de abonos por deuda.
- El estado de deuda no puede marcarse como pagado si `remainingAmount > 0`.
- Todo documento del modulo (`deudor`, `deuda`, `linea`, `abono`) debe persistir tambien su `id` dentro del payload, ademas del ID del path en Firestore.

## 4. Historias de usuario base

### HU-01 Crear deudor
**Como** administrador, **quiero** crear un deudor con sus datos basicos, **para** poder asignarle fiados y hacer seguimiento de su saldo.

### HU-02 Crear deuda con productos y precio pactado
**Como** administrador, **quiero** seleccionar productos, definir cantidad/presentacion y precio pactado por cada uno, **para** generar una deuda real y descontar inventario al instante.

### HU-03 Registrar abono con cuenta destino
**Como** administrador, **quiero** registrar abonos indicando metodo de pago y cuenta financiera, **para** reflejar el ingreso en caja/banco y reducir la deuda pendiente.

### HU-04 Cierre automatico y venta final
**Como** administrador, **quiero** que al completar el total de la deuda se genere automaticamente la venta final con el detalle de productos y pagos, **para** mantener historial comercial y financiero consistente.

## 5. Criterios de aceptacion
- Al crear deuda, el inventario queda descontado inmediatamente.
- El precio de cada producto fiado queda congelado como historico de esa deuda.
- Un abono incrementa la cuenta financiera seleccionada y reduce el saldo pendiente.
- Si un abono supera el saldo pendiente, el sistema debe validar y bloquear o ajustar segun regla definida.
- Al llegar a saldo `0`, se crea la venta automaticamente con trazabilidad de pagos acumulados.
- La deuda cerrada queda visible en historial con sus abonos y su venta asociada.

## 6. Consideraciones de arquitectura (alineadas al proyecto)
- Flujo obligatorio: `Controller -> Repository -> Service -> Firestore`.
- Sin acceso directo a Firebase desde controllers.
- Operaciones de stock, saldo de deuda y saldo financiero deben ser atomicas en services.
- Documentar con `///` los metodos publicos de controller/repository/service/model tocados.
- UI debe reutilizar widgets de `lib/core/widgets/` antes de crear componentes nuevos.