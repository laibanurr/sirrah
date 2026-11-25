
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get luxuryMonochrome {
    return ThemeData(
      scaffoldBackgroundColor: Colors.white,
      primaryColor: Colors.black,
      useMaterial3: true,
      
      colorScheme: ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.black,
        surface: Colors.white,
        onSurface: Colors.black,
        outline: Colors.grey.shade300, 
      ),

      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Courier', color: Colors.black, letterSpacing: 4, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: Colors.black, letterSpacing: 2, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: Colors.black, letterSpacing: 0.5, height: 1.5),
        bodyMedium: TextStyle(color: Colors.black54, letterSpacing: 0.5),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 40),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }
}
