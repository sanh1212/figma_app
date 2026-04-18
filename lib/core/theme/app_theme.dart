import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors (Premium Palette)
  static const Color neonYellow = Color(0xFFBEDE61);
  static const Color neonYellowLight = Color(0xFFF3F370);
  static const Color neonYellowBright = Color(0xFFF2F26F);
  
  static const Color forestGreen = Color(0xFF095B16);
  static const Color carbonDark = Color(0xFF13140D);
  static const Color darkRed = Color(0xFF170202); 

  // Neutral Palette
  static const Color white = Color(0xFFFFFFFF);
  static const Color greyCard = Color(0xFFD9D9D9);
  static const Color greySurface = Color(0xFF272727);
  
  // Legacy Bridge
  static const Color primary = neonYellow;
  static const Color background = carbonDark;
  static const Color surface = Color(0xFF1A2B1A);
  static const Color surfaceLight = Color(0xFF1E321E);
  static const Color cardDark = Color(0xFF131F13);
  
  // Status colors
  static const Color success = Color(0xFF34B600);
  static const Color successBright = Color(0xFF3BEA2E);
  static const Color danger = Color(0xFFF50D11);
  
  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0C4B1);
  static const Color textMuted = Color(0xFF6B8B6B);
  static const Color textBlack = Color(0xFF000000);

  // Status mapping
  static const Color statusNew = Color(0xFFFF4444);
  static const Color statusProcessing = Color(0xFFF0B800);
  static const Color statusSolved = Color(0xFF4CAF50);
  static const Color statusTransferred = Color(0xFF2196F3);
  static const Color statusRejected = Color(0xFF9E9E9E);

  static const Color divider = Color(0xFF2A3D2A);

  // Additional Premium Tokens
  static const Color primaryDark = Color(0xFF1A1D0E);
  static const Color criticalTag = Color(0xFFBC171A);
  static const Color warningTag = Color(0xFFB09400);
  static const Color safeTag = Color(0xFF2E8B57);
  static const Color redAction = Color(0xFFD32F2F);
  static const Color adminBg = Color(0xFF0F1108);

  // New Design Palette (Deep Forest)
  static const Color deepForest = Color(0xFF07240E);
  static const Color quizCorrect = Color(0xFF5ABF3A);
  static const Color quizWrong = Color(0xFFE53935);
  static const Color profileFieldBorder = Color(0xFFBEDE61);
  static const Color quizzizPink = Color(0xFFFF66AA);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.black,
        secondary: AppColors.primaryDark,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.statusNew,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardDark,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceLight,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }
}
