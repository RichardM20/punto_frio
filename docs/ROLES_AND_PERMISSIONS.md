# Permisos por usuario

Catálogo detallado clave → módulo: **[`PERMISSIONS_CATALOG.md`](PERMISSIONS_CATALOG.md)**.

Resumen de claves en Firestore (`users/{uid}.permissions`):

| Clave | Descripción |
|-------|-------------|
| `view_inventory` | Ver inventario y productos |
| `operate_sales_and_debts` | Ventas, fiados y abonos |
| `manage_cash_shift` | Cierre de caja |
| `create_products` | Crear productos |
| `edit_products` | Editar productos |
| `delete_products` | Eliminar productos |
| `manage_financial_accounts` | Gestionar cuentas y transferencias |
| `register_purchases` | Registrar compras |
| `access_suppliers` | Módulo proveedores |
| `access_operational_expenses` | Gastos operativos |
| `view_week_summary` | Semana a semana |
| `create_assistants` | Crear y gestionar ayudantes |
| `access_daily_lending` | Cobra diarios |
| `access_quarter_extracts` | Extractos trimestrales (PDF) |

El **dueño** tiene todos los permisos en `true` en Firestore; no se editan desde la app (solo consola/admin). Los **ayudantes** reciben defaults legacy si falta el mapa y el dueño puede cambiarlos en gestión de ayudantes.

Al **iniciar sesión** (o reabrir la app con sesión activa), si falta el mapa completo en Firestore, la app lo escribe (dueño: todos `true`; ayudante: defaults legacy). La app valida acceso leyendo ese mapa en sesión.

Gestión: Inventario → Ayudantes → switches por permiso.

Guía en lenguaje sencillo (dueño): [`PERMISOS_GUIA_USUARIO.txt`](PERMISOS_GUIA_USUARIO.txt).

Reglas sugeridas: [`firestore_rules_roles.md`](firestore_rules_roles.md).
