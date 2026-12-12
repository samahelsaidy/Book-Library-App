import 'package:flutter/material.dart';

// All main colors and text styles of Book Library App live here.
// Widgets read them with Theme.of(context) instead of hardcoding them.
//   primary            = Olive Green
//   secondaryContainer = Beige
//   surface            = Off-white
class AppTheme {
  static const _olive = Color(0xFF5B7340);
  static const _beige = Color(0xFFEADFC8);
  static const _offWhite = Color(0xFFFAF7F0);
  static const _ink = Color(0xFF2F3A22);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(seedColor: _olive).copyWith(
      primary: _olive,
      onPrimary: Colors.white,
      secondaryContainer: _beige,
      onSecondaryContainer: _ink,
      surface: _offWhite,
      onSurface: _ink,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFD9CDB2)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _offWhite,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 14),
        bodySmall: TextStyle(fontSize: 12),
        labelSmall: TextStyle(fontSize: 11),
      ).apply(bodyColor: _ink, displayColor: _ink),
      appBarTheme: const AppBarTheme(
        backgroundColor: _offWhite,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: _olive, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: _beige,
      ),
    );
  }
}
