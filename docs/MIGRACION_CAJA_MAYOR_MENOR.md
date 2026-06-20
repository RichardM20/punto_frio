# Migración — modelo caja mayor / caja menor

Guía para negocios que ya usaban turnos de caja **legacy** o ayudantes sin caja menor asignada.

## 1. Turnos abiertos legacy (`operating_openings` vacío)

| Situación | Qué hacer |
|-----------|-----------|
| Turno abierto **sin** `operating_openings` | Puedes **cerrarlo con el flujo actual** (arqueo de todas las cuentas con movimiento). No hay consolidación automática menor→mayor ni conciliación bancaria dedicada. |
| Quieres el **nuevo modelo** el mismo día | **Cierra** el turno legacy y **abre uno nuevo** con fondos a cajas menores + cuenta banco del turno. |
| Turno vencido (día anterior) | Ciérralo antes de operar; el gate de la app lo exige. |

No hay script de migración automática de documentos `cash_shifts` abiertos: el cierre manual es la vía segura.

## 2. Ayudantes existentes

1. Dueño → **Inventario → Ayudantes**.
2. Asigna **caja menor** (`default_operating_cash_account_id`) a cada ayudante que cobre en efectivo.
3. El ayudante debe **cerrar sesión y volver a entrar** para cargar la asignación en el dispositivo.

Sin asignación, la app **bloquea cobros en efectivo** (ventas y abonos fiado) cuando el turno usa el modelo mayor/menor.

La caja asignada debe estar en **`operating_openings`** del turno abierto (el dueño la incluye al abrir el día).

## 3. Firestore — reglas a desplegar

Ver bloque actualizado en [`docs/firestore_rules_roles.md`](firestore_rules_roles.md) (dueño puede `update` en perfiles `assistant` de su negocio).

Campo nuevo: `default_operating_cash_account_id` en `users/{assistantUid}`.

## 4. Checklist post-despliegue

- [ ] Reglas `users` y `cash_shifts` desplegadas (`businessUserId()`).
- [ ] Al menos una **caja menor** activa en Inventario → Cuentas.
- [ ] Ayudantes con caja menor asignada.
- [ ] Apertura de turno con menores + banco (si aplica).
- [ ] Prueba: venta efectivo ayudante solo en su caja; venta banco solo en cuenta del turno.
- [ ] Cierre con arqueo menores + conciliación banco.

## 5. Referencia

Plan completo: `.cursor/plans/modelo_caja_mayor-menor.plan.md`
