# Firebase, flavors y despliegue (Android / iOS / web)

Documentación operativa de **identificadores de app**, **Firebase multi-app**, **inicialización en Dart** y **nombres de colección Firestore** en modo debug. Mantener alineado con `lib/firebase_options.dart`, `android/app/build.gradle.kts` y el proyecto Xcode.

**Última revisión:** 2 de mayo de 2026.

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
2. `configureFirestoreCollectionNamesForApp(nativePackageName: packageName)` en `firebase_service.dart` — alinea el prefijo `pruebas_` en nombres de colección con flavor (ver sección siguiente).
3. `Firebase.initializeApp(options: DefaultFirebaseOptions.firebaseOptionsForNativePackage(packageName))`.
4. `DefaultFirebaseOptions.isDeveloperNativeId` detecta sufijo **`.dev`** (válido en Android e iOS con los ids anteriores).

**Regla:** sin Firebase directo en controllers; solo `Firebase.initializeApp` en `main` y servicios que usan `FirebaseFirestore.instance` / Auth ya inicializados.

---

## Firestore: prefijo `pruebas_` solo en flavor `developer`

En `lib/data/services/firebase_service.dart`, `_collectionName(base)` devuelve **`pruebas_<base>`** solo cuando el entorno se considera **developer**; en **prod** devuelve **`<base>`** (p. ej. `products`).

**Criterio (en orden):**

1. **`--dart-define=APP_FLAVOR=developer`** → siempre prefijo `pruebas_`.
2. **`--dart-define=APP_FLAVOR=prod`** → nunca prefijo.
3. Si no hay define: se usa [PackageInfo.packageName] pasado a `configureFirestoreCollectionNamesForApp` en `main` — prefijo si el id nativo termina en **`.dev`** ([`DefaultFirebaseOptions.isDeveloperNativeId`](../lib/firebase_options.dart)), coherente con el flavor **developer** en Android/iOS.

**Web:** `--flavor` no cambia el bundle; las configuraciones de `.vscode/launch.json` incluyen **`--dart-define=APP_FLAVOR=...`** para alinear Firestore con el flavor elegido.

**Efecto:** en **developer** la app puede leer/escribir colecciones `pruebas_*` distintas a producción. Si no hay datos bajo `pruebas_*`, los listados pueden verse vacíos aunque Auth funcione.

El prefijo aplica a **cualquier** nombre resuelto por `_collectionName`, incluidas subcolecciones (p. ej. `pruebas_suppliers/{id}/pruebas_balance_movements` cuando aplica).

**Operación:** poblar `pruebas_*` en el proyecto, usar flavor **prod** para ver datos sin prefijo, o alinear reglas/datos según política del equipo.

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
