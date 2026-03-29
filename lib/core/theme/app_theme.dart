import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(
    0xFFFF0000,
  ); // Red for alert/punishment
  static const Color secondaryColor = Color(0xFF00FF00); // Green for success
  static const Color accentColor = Color(
    0xFFFFFF00,
  ); // Yellow for warning/focus
  static const Color backgroundColor = Color(0xFF050505); // Deep black
  static const Color surfaceColor = Color(0xFF1A1A1A); // Dark grey

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundColor,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: secondaryColor,
      surface: surfaceColor,
      background: backgroundColor,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Courier', // Monospace for terminal feel
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
        color: Colors.white,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Courier',
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Courier',
        fontSize: 16,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Courier',
        fontSize: 14,
        color: Colors.grey,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: 'Courier',
          fontWeight: FontWeight.bold,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ), // Sharp edges
      ),
    ),
    cardTheme: const CardThemeData(
      color: surfaceColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey, width: 0.5),
        borderRadius: BorderRadius.zero,
      ),
    ),
  );
}
