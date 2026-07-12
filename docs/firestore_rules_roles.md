# Firestore — reglas RBAC (dueño / ayudante) + negocio compartido

La app guarda el rol en **`users/{uid}`** (`role`: `owner` | `assistant`). Los ayudantes llevan **`owner_user_id`** = `uid` del dueño que los creó. Los documentos operativos (productos, ventas, fiados, etc.) usan **`user_id` = dueño del negocio**, no el `uid` del ayudante.

Getter: `collectionNameUsers` en `lib/data/services/general/firebase_service.dart` (prefijo `pruebas_` solo en flavor developer).

**No sustituye** tu archivo completo de reglas: fusiona los helpers y bloques `match` dentro de `match /databases/{database}/documents { ... }`.

## Helpers

```javascript
function signedIn() {
  return request.auth != null;
}

function userDoc() {
  return get(/databases/$(database)/documents/users/$(request.auth.uid));
}

function userRole() {
  return userDoc().data.role;
}

function isOwner() {
  return signedIn() && userRole() == 'owner';
}

function isAssistant() {
  return signedIn() && userRole() == 'assistant';
}

// Tenant de negocio: dueño = su uid; ayudante = owner_user_id del perfil.
function businessUserId() {
  return isAssistant()
    ? userDoc().data.owner_user_id
    : request.auth.uid;
}

function ownsResource() {
  return signedIn() && resource.data.user_id == businessUserId();
}

function ownsRequest() {
  return signedIn() && request.resource.data.user_id == businessUserId();
}
```

## Colección `users`

```javascript
match /users/{userId} {
  allow read: if signedIn() && request.auth.uid == userId;

  // Dueño crea perfil de ayudante vinculado a su negocio.
  allow create: if isOwner()
    && request.resource.data.role == 'assistant'
    && request.resource.data.owner_user_id == request.auth.uid
    && request.resource.data.keys().hasAll(['email', 'name', 'role', 'owner_user_id']);

  // Bootstrap: el propio usuario crea su doc owner si aún no existe perfil.
  allow create: if signedIn()
    && request.auth.uid == userId
    && request.resource.data.role == 'owner'
    && !('owner_user_id' in request.resource.data);

  allow update: if isOwner() && request.auth.uid == userId
    && request.resource.data.role == resource.data.role;

  // Dueño actualiza perfiles de ayudantes de su negocio (p. ej. caja menor).
  allow update: if isOwner()
    && resource.data.role == 'assistant'
    && resource.data.owner_user_id == request.auth.uid
    && request.resource.data.role == 'assistant'
    && request.resource.data.owner_user_id == resource.data.owner_user_id;

  allow delete: if false;
}
```

Ajusta el bootstrap `create` según tu política (p. ej. solo vía consola en prod).

## Productos — ayudante solo lectura

```javascript
match /products/{productId} {
  allow read: if signedIn() && ownsResource();
  allow create, update, delete: if isOwner() && ownsRequest();
}
```

(Repite el patrón `ownsResource` / `ownsRequest` como en tus reglas actuales de `products`.)

## Cuentas y movimientos financieros — solo dueño

Aplicar `isOwner()` en escritura (y opcionalmente lectura) de:

- `financial_accounts`
- `balance_transfers`
- `account_balance_credits`
- `owner_profit_withdrawals`
- `owner_profit_reinvest_decisions`

Ejemplo:

```javascript
match /financial_accounts/{accountId} {
  allow read: if signedIn() && ownsResource();
  allow create, update: if isOwner() && ownsRequest();
  allow delete: if false;
}
```

Campos relevantes en `financial_accounts`: `is_caja_mayor` (bool; máximo una cuenta activa por negocio — efectivo o banco; validado en app).

Campos opcionales de **recordatorio de cierre** en `users/{ownerUid}`: `cash_close_reminder_enabled`, `cash_close_reminder_hour`, `cash_close_reminder_minute` (solo el dueño escribe su perfil).

Campo opcional **`business_display_name`** (string): nombre del negocio mostrado en el AppBar de Inventario. Solo el dueño escribe su propio documento; los ayudantes lo leen del perfil del dueño (`owner_user_id`).

Para que un ayudante pueda leer el nombre del negocio, ampliar la regla `read` de `users`:

```javascript
allow read: if signedIn() && (
  request.auth.uid == userId
  || (isAssistant() && userId == userDoc().data.owner_user_id)
);
```

Colección de turnos: [`docs/firestore_rules_cash_shifts.md`](firestore_rules_cash_shifts.md).

## Ventas, compras, fiados — operación del ayudante

Con `ownsResource` / `ownsRequest` basados en `businessUserId()`:

- **Lectura** del inventario y datos del dueño para el ayudante.
- **Escritura** de ventas/fiados con `user_id` del dueño (`ownsRequest`).
- **`user_name`** en la app sigue siendo el nombre del ayudante (auditoría).

Colecciones: `sales`, `purchases`, `debts`, `debtors`, subcolecciones de detalle/pago.

Opcional: denegar **`purchases` create** al ayudante si no debe registrar compras:

```javascript
match /purchases/{purchaseId} {
  allow read: if signedIn() && ownsResource();
  allow create, update: if isOwner() && ownsRequest();
}
```

## Migración de ayudantes existentes

Si creaste ayudantes antes del tenant compartido, en consola Firebase añade en cada `users/{assistantUid}`:

```json
{ "owner_user_id": "<uid_del_dueño>" }
```

O vuelve a crear la cuenta desde **Inventario → Crear ayudante** (dueño logueado).

## Campo `default_operating_cash_account_id` (caja menor del ayudante)

Opcional en `users/{assistantUid}`: id de cuenta de efectivo **no** caja mayor. La app lo usa para preseleccionar cobros en efectivo y bloquear ventas si falta o no está abierta en el turno.

- Asignación: **Inventario → Ayudantes** (dueño).
- Migración de ayudantes antiguos: ver [`docs/MIGRACION_CAJA_MAYOR_MENOR.md`](MIGRACION_CAJA_MAYOR_MENOR.md).

## Índice

Query `users` con `where('role', isEqualTo: 'owner').limit(1)` puede requerir índice simple en `role` (consola Firebase).

## Despliegue

1. Fusionar helpers + `users` + restricciones por colección en `firestore.rules`.
2. Desplegar en Firebase (prod y developer según [`docs/FIREBASE_AND_FLAVORS.md`](FIREBASE_AND_FLAVORS.md)).
3. Verificar: dueño con productos → login ayudante → ve catálogo → venta aparece en historial del dueño.
4. Intentar escritura de producto con ayudante (debe fallar en reglas).
