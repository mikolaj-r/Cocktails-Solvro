import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'src/ui/home.dart';

// Entry point of the application

void main() async {
  // Ensures Flutter engine is initialized before async calls
  WidgetsFlutterBinding.ensureInitialized();

  // Load persisted user preferences
  final preferences = await SharedPreferences.getInstance();

  final theme = preferences.getInt('themeMode') ?? 0;

  final language = preferences.getString('languageCode') ?? 'en';

  // Run the app with initial configuration
  runApp(MyApp(
    initialThemeMode: ThemeMode.values[theme],
    initialLocale: Locale(language),
  ));
}

// Root widget of the application
// Holds theme and locale
class MyApp extends StatefulWidget {
  final ThemeMode initialThemeMode;
  final Locale initialLocale;

  const MyApp({
    super.key,
    required this.initialThemeMode,
    required this.initialLocale,
  });

  // Provides access to the nearest MyAppState in the widget tree
  // This allows child widgets to update global app settings
  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;

  @override
  State<MyApp> createState() => _MyAppState();
}

// Manages global theme and locale
class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;
  late Locale _locale;

  @override
  void initState() {
    super.initState();

    // Initialize state from values passed to the widget
    _themeMode = widget.initialThemeMode;
    _locale = widget.initialLocale;
  }

  // Updates the app theme
  void setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', mode.index);
  }

  // Updates the app locale
  void setLocale(Locale locale) async {
    setState(() => _locale = locale);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cocktails',
      locale: _locale,
      
      // Localization configuration
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,

      // Light and dark themes
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),

      // Controls which theme is currently active
      themeMode: _themeMode,

      // Root screen
      home: const HomeScreen(),
    );
  }

  //Styling themes
  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3F0071),
        brightness: Brightness.light,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF3F0071),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 4,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3F0071),
        brightness: Brightness.dark,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF3F0071),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 4,
        color: const Color(0xFF150050),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF150050),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }
}