import 'dart:io'; // 🚨 ADDED FOR WINDOWS REGISTRY BYPASS 🚨
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart'
    show CupertinoLocalizations, CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart'; 

// --- THE GREAT PIVOT IMPORTS ---
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// 🚨 IMPORT THE SPLASH SCREEN
import 'core/constants.dart';
import 'ui/screens/splash_screen.dart'; 

// 🚨 NEW IMPORT: THE HIGHLANDER RULE 
import 'package:windows_single_instance/windows_single_instance.dart';

// 🚨 UPDATE: Added "List<String> args" so the app can catch the deep link from Chrome
Future<void> main(List<String> args) async {
  // 1. Initialize core Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // ====================================================================
  // 🚨 WINDOWS PC DEEP LINK REGISTRY FIX (ZERO DEPENDENCIES) 🚨
  // Tells the Windows OS to route logins back to the game instead of a blank screen
  // ====================================================================
  if (!kIsWeb && Platform.isWindows) {
    try {
      final appPath = Platform.resolvedExecutable;
      // 1. Create the base registry key
      Process.runSync('reg', ['add', r'HKCU\Software\Classes\io.supabase.squaredcircle', '/ve', '/d', 'URL:io.supabase.squaredcircle', '/f']);
      // 2. Mark it as a URL Protocol
      Process.runSync('reg', ['add', r'HKCU\Software\Classes\io.supabase.squaredcircle', '/v', 'URL Protocol', '/d', '', '/f']);
      // 3. Tell Windows exactly which .exe file to open
      Process.runSync('reg', ['add', r'HKCU\Software\Classes\io.supabase.squaredcircle\shell\open\command', '/ve', '/d', '"$appPath" "%1"', '/f']);
    } catch (e) {
      debugPrint("Registry Error: $e");
    }
  }
  
  // 2. Wake up the translation engine
  await EasyLocalization.ensureInitialized(); 

  // ====================================================================
  // 🚨 THE FIX: COMPLETELY UNLOCK ALL ORIENTATIONS 🚨
  // ====================================================================
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // 3. Load .env on native platforms (skip on Web so static hosts that ignore
  //    dotfiles never 404 on assets/.env and crash startup).
  String supabaseUrl = kSupabaseUrlEnv;
  String supabaseAnonKey = kSupabaseAnonKeyEnv;

  if (!kIsWeb) {
    try {
      await dotenv.load(fileName: ".env");
      if (supabaseUrl.isEmpty) {
        supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
      }
      if (supabaseAnonKey.isEmpty) {
        supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';
      }
    } catch (e) {
      debugPrint("dotenv load skipped/failed (continuing offline-safe): $e");
    }
  }

  // 4. Fire up the pure-Dart Supabase Engine when credentials are available.
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      isSupabaseInitialized = true;
    } catch (e) {
      isSupabaseInitialized = false;
      debugPrint("Supabase initialization skipped/failed: $e");
    }
  } else {
    isSupabaseInitialized = false;
    debugPrint("Supabase keys not configured; running in offline/demo mode.");
  }

  // ====================================================================
  // 🚨 4.5 THE HIGHLANDER RULE: PREVENT MULTIPLE COPIES ON PC 🚨
  // ====================================================================
  if (!kIsWeb && Platform.isWindows) {
    await WindowsSingleInstance.ensureSingleInstance(
      args,
      "squared_circle_tycoon_app_id", // A unique ID for Windows to track
      onSecondWindow: (List<String> newArgs) {
        // When Chrome tries to open a second copy, intercept the deep link!
        if (newArgs.isNotEmpty) {
          final deepLink = newArgs.first;
          final uri = Uri.tryParse(deepLink);
          if (uri != null && isSupabaseInitialized) {
            // Pass the login token directly into your ALREADY RUNNING game
            Supabase.instance.client.auth.getSessionFromUrl(uri);
          }
        }
      },
    );
  }
  
  // 5. Run the app: ProviderScope wraps EasyLocalization, which wraps MyApp
  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: const [
          Locale('en'), 
          Locale('es'), 
          Locale('pt')
        ],
        path: 'assets/translations', // Points to your dictionary folder
        fallbackLocale: const Locale('en'), 
        child: const MyApp(), 
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final delegates = <LocalizationsDelegate<dynamic>>[
      ...context.localizationDelegates,
    ];
    if (!delegates.any((d) => d.type == MaterialLocalizations)) {
      delegates.add(GlobalMaterialLocalizations.delegate);
    }
    if (!delegates.any((d) => d.type == WidgetsLocalizations)) {
      delegates.add(GlobalWidgetsLocalizations.delegate);
    }
    if (!delegates.any((d) => d.type == CupertinoLocalizations)) {
      delegates.add(GlobalCupertinoLocalizations.delegate);
    }

    return MaterialApp(
      title: 'Squared Circle Tycoon',
      debugShowCheckedModeBanner: false,

      // 🚨 CRITICAL LOCALIZATION HOOKS 🚨
      // Always guarantee Material, Widgets, and Cupertino localizations alongside EasyLocalization
      localizationsDelegates: delegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,

      theme: ThemeData(
        // NOIR THEME CONFIGURATION
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212), // Charcoal Black
        cardColor: const Color(0xFF1E1E1E), // Card Grey
        primaryColor: const Color(0xFFFFD740), // Gold Accent
        
        // SMOOTH PAGE TRANSITIONS
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
            TargetPlatform.linux: ZoomPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: ZoomPageTransitionsBuilder(), 
          },
        ),

        // Font Styles (Clean Sans-Serif)
        fontFamily: 'Roboto', 
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFFEEEEEE), letterSpacing: 1.5),
          displayMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFEEEEEE)),
          bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFEEEEEE)),
          bodyMedium: TextStyle(fontSize: 14, color: Color(0xFFAAAAAA)), // Subtitles
        ),

        // Button Styles (Rectangular, Physical feel)
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFD740), // Gold default
            foregroundColor: Colors.black, // Black text on Gold
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), // Slight curve
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
        ),

        // AppBar Style
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFFFFD740), 
            fontSize: 22, 
            fontWeight: FontWeight.bold, 
            letterSpacing: 2.0
          ),
        ), 
        colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(secondary: const Color(0xFF18FFFF)), // Cyan Accent
      ),
      
      // Set the Entry Point to the Splash Screen
      home: const SplashScreen(), 
    );
  }
}