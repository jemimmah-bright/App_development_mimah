import 'package:flutter/material.dart';

class AGTVTheme {
  static const Color green = Color(0xFF178A0E);
  static const Color yellow = Color(0xFFFCD900);
  static const Color white = Colors.white;

  static ThemeData themeData = ThemeData(
    primaryColor: green,
    scaffoldBackgroundColor: white,
    colorScheme: ColorScheme.fromSwatch().copyWith(
      primary: green,
      secondary: yellow,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: green,
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(
        color: Colors.black,
        fontSize: 16,
      ),
    ),
  );
}
