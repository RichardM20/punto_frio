import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:punto_frio_donde_angel/data/data.dart';
import 'package:punto_frio_donde_angel/modules/modules.dart';
import 'core/core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureWebUrlStrategy();
  await initializeDateFormatting('es');
  final packageInfo = await PackageInfo.fromPlatform();
  configureFirestoreCollectionNamesForApp(
    nativePackageName: packageInfo.packageName,
  );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.firebaseOptionsForNativePackage(
      packageInfo.packageName,
    ),
  );

  // Carga la sesión del usuario y las preferencias
  await PreferencesStorage.instance.loadFromStorage();
  await UserSessionStorageService.instance.loadFromStorage();
  // Inicializa el servicio de autenticación
  Get.put(AuthFirebaseService(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventary Beer App',
      locale: const Locale('es'),
      fallbackLocale: const Locale('es'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('en')],
      defaultTransition: Transition.cupertino,
      theme: ThemeData(
        chipTheme: ChipThemeData(
          shape: quickActionChipShape,
          selectedColor: AppDesignTokens.primary,
        ),
        primarySwatch: Colors.blue,
        primaryColor: AppDesignTokens.primary,
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: AppDesignTokens.primary,
          onPrimary: AppDesignTokens.onPrimary,
          secondary: Colors.indigoAccent,
          onSecondary: Colors.white,
          error: Colors.red,
          onError: Colors.white,
          surface: AppDesignTokens.surface,
          onSurface: AppDesignTokens.onSurface,
          surfaceContainerHighest: Colors.grey.shade400,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AppDesignTokens.surface,
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppDesignTokens.primary,
          foregroundColor: AppDesignTokens.onPrimary,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppDesignTokens.primary,
          foregroundColor: Colors.black87,
          iconTheme: IconThemeData(color: AppDesignTokens.onPrimary),
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppDesignTokens.onPrimary,
          ),
          elevation: 0,
        ),
      ),
      getPages: AppPages.pages,
      initialRoute: Routes.LOGIN,
      unknownRoute: GetPage(name: Routes.LOGIN, page: () => LoginPage()),
      initialBinding: MainBindings(),
    );
  }
}
