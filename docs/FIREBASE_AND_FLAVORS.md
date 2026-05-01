# Firebase, flavors y despliegue (Android / iOS / web)

Documentación operativa de **identificadores de app**, **Firebase multi-app**, **inicialización en Dart** y **nombres de colección Firestore** en modo debug. Mantener alineado con `lib/firebase_options.dart`, `android/app/build.gradle.kts` y el proyecto Xcode.

**Última revisión:** 27 de abril de 2026.

---

## Identificadores nativos

| Plataforma | Flavor `prod` | Flavor `developer` |
|------------|---------------|---------------------|
| **Android** `applicationId` | `com.angeldev.inventary_beer_app` | `com.angeldev.inventary_beer_app.dev` (sufijo `.dev` vía `applicationIdSuffix`) |
| **iOS** `PRODUCT_BUNDLE_IDENTIFIER` | `com.angeldev.inventary-beer-app` | `com.angeldev.inventary-beer-app.dev` |

**Nota iOS:** Firebase no acepta guion bajo (`_`) en el bundle ID de apps iOS registradas; el segmento equivalente a `inventary_beer_app` en Android usa **guión**: `inventary-beer-app`. Android puede conservar `_` en el `applicationId`.

El **nombre del paquete Dart** (`pubspec.yaml` → `name: punto_frio_donde_angel`) es independiente de los IDs anteriores.

---

## Flavors (Gradle y Xcode)

- **Android:** `android/app/build.gradle.kts` — dimensión `app`, product flavors `prod` (por defecto) y `developer`. El flavor `developer` define `resValue("string", "app_name", "Inventary Beer App (dev)")` para el launcher; `prod` usa `android/app/src/main/res/values/strings.xml`.
- **iOS:** esquemas compartidos `prod` y `developer` en `ios/Runner.xcodeproj/xcshareddata/xcschemes/`. Configuraciones de build `Debug-prod`, `Debug-developer`, `Release-*`, `Profile-*`. En configuraciones **\*-developer** del target Runner se definen `INFOPLIST_KEY_CFBundleDisplayName` y `INFOPLIST_KEY_CFBundleName` = `Inventary Beer App (dev)`.
- **Podfile:** mapeo de cada configuración Xcode a `:debug` / `:release` para CocoaPods.
- **Flutter xcconfig por flavor:** `ios/Flutter/Debug-prod.xcconfig`, `Debug-developer.xcconfig`, `Release-*.xcconfig`, `Profile-*.xcconfig` — incluyen el `Pods-Runner.*.xcconfig` correcto y `Generated.xcconfig`.

**CLI típico:**

```bash
flutter run --flavor prod -t lib/main.dart
flutter run --flavor developer -t lib/main.dart
flutter build apk --flavor prod
flutter build apk --flavor developer
flutter build ios --flavor prod
flutter build ios --flavor developer
```

En **web**, `--flavor` no cambia bundle; Firebase web sigue siendo una sola app en `firebase_options` (`web`).

---

## Archivos de configuración Firebase

| Archivo | Rol |
|---------|-----|
| `android/app/google-services.json` | Uno o más clientes Android en el array `client` (uno por `package_name`). Debe incluir **prod** y **developer** si ambos se publican. |
| `ios/Runner/GoogleService-Info.plist` | App iOS **prod** (referencia nativa; la inicialización principal usa Dart). |
| `ios/Runner/GoogleService-Info-Developer.plist` | Copia de consola para bundle **developer** (referencia; opcional para scripts de copia por flavor). |
| `lib/firebase_options.dart` | Opciones `FirebaseOptions` por plataforma; **dos pares** Android (`android` / `androidDeveloper`) e iOS (`ios` / `iosDeveloper`) alineados con los `mobilesdk_app_id` / `GOOGLE_APP_ID` de la consola. |
| `firebase.json` | Salida FlutterFire / hosting; revisar tras `flutterfire configure`. |

Tras registrar apps nuevas en la consola, **volver a descargar** `google-services.json` unificado o ejecutar **`flutterfire configure`**. Si el CLI sobrescribe `firebase_options.dart`, **reaplicar** manualmente la lógica de flavors (`firebaseOptionsForNativePackage`, constantes `*Developer`) si FlutterFire no la genera.

---

## Inicialización Firebase en Dart (`lib/main.dart`)

1. `PackageInfo.fromPlatform()` → `packageName` (Android: `applicationId`; iOS: bundle id).
2. `Firebase.initializeApp(options: DefaultFirebaseOptions.firebaseOptionsForNativePackage(packageName))`.
3. `DefaultFirebaseOptions.isDeveloperNativeId` detecta sufijo **`.dev`** (válido en Android e iOS con los ids anteriores).

**Regla:** sin Firebase directo en controllers; solo `Firebase.initializeApp` en `main` y servicios que usan `FirebaseFirestore.instance` / Auth ya inicializados.

---

## Firestore: prefijo `pruebas_` en modo debug

En `lib/data/services/firebase_service.dart`, `_collectionName(base)` devuelve:

- **`pruebas_<base>`** si `kDebugMode == true` (p. ej. `pruebas_products`),
- **`<base>`** en release/profile (p. ej. `products`).

**Efecto:** en depuración la app lee y escribe colecciones **distintas** a producción. Si los datos reales están solo en `products` y corres en **debug**, los streams pueden aparecer **vacíos** aunque Auth y `userId` funcionen.

El prefijo aplica a **cualquier** nombre resuelto por `_collectionName`, incluidas subcolecciones cuyo segmento se define así (p. ej. movimientos de proveedor bajo `pruebas_suppliers/{id}/pruebas_balance_movements` en debug).

**Operación:** o bien poblar `pruebas_*` en el mismo proyecto, o probar release/profile, o alinear reglas/datos de entorno según política del equipo (cambiar esta lógica implica decisión explícita y actualizar este doc).

---

## VS Code / Cursor

`.vscode/launch.json` — configuraciones con `toolArgs: ["--flavor", "prod"|"developer"]` y variantes web (Chrome). Comentarios en el archivo resumen Firebase y comandos de build APK/web.

---

## Script de release (`scripts/release_apk_and_web.sh`)

Hoy ejecuta `flutter build apk --release` **sin** `--flavor`. Con flavors activos, conviene usar **`--flavor prod`** (u otra política documentada) para el APK de tienda; alinear el script cuando el equipo lo decida.

---

## Referencias cruzadas

- Capas y checklist técnico: [`docs/ARCHITECTURE.md`](ARCHITECTURE.md).
- Producto y backlog: [`PROJECT_CONTEXT.md`](../PROJECT_CONTEXT.md).
