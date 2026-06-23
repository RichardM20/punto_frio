# Permisos por usuario

Catálogo de claves en Firestore (`users/{uid}.permissions`):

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

El **dueño** tiene todos los permisos implícitos. Los **ayudantes** sin mapa `permissions` conservan el comportamiento legacy: inventario, ventas/fiados y cierre de caja.

Gestión: Inventario → Ayudantes → switches por permiso.

Reglas sugeridas: [`firestore_rules_roles.md`](firestore_rules_roles.md).
