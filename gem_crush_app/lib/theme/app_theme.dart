import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const bgMain   = Color(0xFFFFF0F5); // lavender blush
  static const bgMid    = Color(0xFFFFD6E7); // light rose
  static const bgDeep   = Color(0xFFFFB6C1); // light pink
  static const bgCard   = Color(0xFFFFF8FB); // near white pink

  // Pinks
  static const pink     = Color(0xFFFF69B4); // hot pink
  static const deepPink = Color(0xFFFF1493); // deep pink
  static const rose     = Color(0xFFFF4D94); // rose
  static const coral    = Color(0xFFFF6B9D); // coral pink
  static const magenta  = Color(0xFFE91E8C); // magenta

  // Text
  static const textDark = Color(0xFF8B0045); // dark rose
  static const textMid  = Color(0xFFBB3377); // medium rose
  static const textSoft = Color(0xFFDD88AA); // soft pink text

  // UI
  static const border   = Color(0xFFFFAACC); // pink border
  static const shadow   = Color(0xFFFF69B4); // pink shadow
  static const gold     = Color(0xFFFFD700); // stars/score
  static const white    = Color(0xFFFFFFFF);

  // Grid
  static const gridBg   = Color(0xFFFFF4F8); // very light pink
  static const gridBorder = Color(0xFFFFAACC);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgMain,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.pink,
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold, color: AppColors.textDark),
          bodyLarge: TextStyle(fontFamily: 'Arial', color: AppColors.textDark),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deepPink,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
        ),
      );
}
