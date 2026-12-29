import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFF2E7D32); // Verde accessibile (WCAG AA > 4.5:1 con bianco)
const Color onPrimaryColor = Colors.white;
const Color secondaryColor = Color(0xFF66BB6A);
const Color backgroundColorLight = Color(0xFFF9FBE7);
const Color backgroundColorDark = Color(0xFF263238);
const Color cardColorLight = Colors.white;
const Color cardColorDark = Color(0xFF37474F);
const Color errorColorLight = Color(0xFFD32F2F);
const Color errorColorDark = Color(0xFFE57373);

/// Classe per centralizzare la configurazione dei temi dell'app.
class AppTheme {
  AppTheme._();

  /// Definizione del TEMA CHIARO per l'applicazione.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      onPrimary: onPrimaryColor,
      secondary: secondaryColor,
      surface: cardColorLight,
      error: errorColorLight,
    ),
    scaffoldBackgroundColor: backgroundColorLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: onPrimaryColor,
      elevation: 4,
    ),
    cardTheme: const CardThemeData(
      color: cardColorLight,
      elevation: 1,
      margin: EdgeInsets.all(8),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: onPrimaryColor,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: onPrimaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  /// Definizione del TEMA SCURO per l'applicazione.
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      onPrimary: onPrimaryColor,
      secondary: secondaryColor,
      surface: cardColorDark,
      error: errorColorDark,
    ),
    scaffoldBackgroundColor: backgroundColorDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: cardColorDark,
      elevation: 2,
    ),
    cardTheme: const CardThemeData(
      color: cardColorDark,
      elevation: 2,
      margin: EdgeInsets.all(8),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: onPrimaryColor,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: onPrimaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}
