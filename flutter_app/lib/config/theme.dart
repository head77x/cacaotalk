import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class KokoaColors {
  // Primary KakaoTalk yellow
  static const Color primary = Color(0xFFFEE500);
  static const Color primaryDark = Color(0xFFE6CE00);
  static const Color primaryLight = Color(0xFFFFF176);

  // Background colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF1C1C1E);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2C2C2E);

  // Chat bubble colors
  static const Color bubbleMine = Color(0xFFFEE500);
  static const Color bubbleOther = Color(0xFFFFFFFF);
  static const Color bubbleMineText = Color(0xFF1A1A1A);
  static const Color bubbleOtherText = Color(0xFF1A1A1A);

  // Text colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6D6D6D);
  static const Color textHint = Color(0xFFAAAAAA);

  // Status colors
  static const Color online = Color(0xFF4CAF50);
  static const Color unread = Color(0xFFFF3B30);

  // Bottom nav
  static const Color navActive = Color(0xFF1A1A1A);
  static const Color navInactive = Color(0xFFAAAAAA);

  // Divider
  static const Color divider = Color(0xFFEEEEEE);

  // AppBar
  static const Color appBar = Color(0xFFFEE500);
  static const Color appBarText = Color(0xFF1A1A1A);
}

class KokoaTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: KokoaColors.primary,
        secondary: KokoaColors.primaryDark,
        surface: KokoaColors.surfaceLight,
        background: KokoaColors.background,
        onPrimary: KokoaColors.textPrimary,
        onSurface: KokoaColors.textPrimary,
      ),
      scaffoldBackgroundColor: KokoaColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: KokoaColors.appBar,
        foregroundColor: KokoaColors.appBarText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSans(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: KokoaColors.appBarText,
        ),
        iconTheme: const IconThemeData(color: KokoaColors.appBarText),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: KokoaColors.surfaceLight,
        selectedItemColor: KokoaColors.navActive,
        unselectedItemColor: KokoaColors.navInactive,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 10),
      ),
      textTheme: GoogleFonts.notoSansTextTheme().copyWith(
        bodyLarge: GoogleFonts.notoSans(color: KokoaColors.textPrimary),
        bodyMedium: GoogleFonts.notoSans(color: KokoaColors.textPrimary),
        titleLarge: GoogleFonts.notoSans(
          fontWeight: FontWeight.bold,
          color: KokoaColors.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KokoaColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      dividerTheme: const DividerThemeData(
        color: KokoaColors.divider,
        thickness: 0.5,
        space: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: KokoaColors.primary,
        secondary: KokoaColors.primaryDark,
        surface: KokoaColors.surfaceDark,
        background: KokoaColors.backgroundDark,
        onPrimary: KokoaColors.textPrimary,
        onSurface: Colors.white,
      ),
      scaffoldBackgroundColor: KokoaColors.backgroundDark,
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF2C2C2E),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.notoSans(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
