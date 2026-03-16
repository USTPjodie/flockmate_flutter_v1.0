import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Brand Colors (matching React Native app)
  static const Color primary = Color(0xFF00623A);
  static const Color primaryDark = Color(0xFF004D2E);
  static const Color primaryLight = Color(0xFFE0F2E9);
  static const Color accent = Color(0xFFBB8A52);
  static const Color highlight = Color(0xFFFFBA00);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF8FAFC);
  static const Color gray = Color(0xFF94A3B8);
  static const Color darkGray = Color(0xFF334155);
  static const Color black = Color(0xFF0F172A);
  static const Color nearlyBlack = Color(0xFF213333);
  static const Color nearlyWhite = Color(0xFFFEFEFE);
  static const Color notWhite = Color(0xFFEDF0F2);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  static const String fontName = 'WorkSans';

  static const TextTheme textTheme = TextTheme(
    headlineMedium: display1,
    headlineSmall: headline,
    titleLarge: title,
    titleSmall: subtitle,
    bodyMedium: body2,
    bodyLarge: body1,
    bodySmall: caption,
  );

  static const TextStyle display1 = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.bold,
    fontSize: 36,
    letterSpacing: 0.4,
    height: 0.9,
    color: nearlyBlack,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.bold,
    fontSize: 24,
    letterSpacing: 0.27,
    color: nearlyBlack,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.bold,
    fontSize: 16,
    letterSpacing: 0.18,
    color: nearlyBlack,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    letterSpacing: -0.04,
    color: darkGray,
  );

  static const TextStyle body2 = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    letterSpacing: 0.2,
    color: darkGray,
  );

  static const TextStyle body1 = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    letterSpacing: -0.05,
    color: darkGray,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontName,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    letterSpacing: 0.2,
    color: gray,
  );

  // Dark mode surface colors
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkInput = Color(0xFF2D3F55);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkSubtext = Color(0xFF94A3B8);

  static ThemeData buildDarkTheme() {
    final ColorScheme colorScheme = ColorScheme(
      primary: primary,
      primaryContainer: primaryDark,
      secondary: accent,
      secondaryContainer: accent.withOpacity(0.2),
      surface: darkSurface,
      error: error,
      onPrimary: white,
      onSecondary: white,
      onSurface: darkText,
      onError: white,
      brightness: Brightness.dark,
    );

    return ThemeData(
      colorScheme: colorScheme,
      textTheme: textTheme.apply(
        bodyColor: darkText,
        displayColor: darkText,
      ),
      fontFamily: fontName,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: fontName,
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: white,
        ),
        iconTheme: IconThemeData(color: white),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: darkCard,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: fontName,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        hintStyle: const TextStyle(color: darkSubtext, fontFamily: fontName),
        labelStyle: const TextStyle(color: darkSubtext, fontFamily: fontName),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkSurface,
        selectedItemColor: primary,
        unselectedItemColor: darkSubtext,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        selectedLabelStyle: TextStyle(fontFamily: fontName, fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontFamily: fontName, fontSize: 12),
      ),
      dividerColor: darkBorder,
      useMaterial3: true,
    );
  }

  static ThemeData buildLightTheme() {
    final ColorScheme colorScheme = ColorScheme(
      primary: primary,
      primaryContainer: primaryLight,
      secondary: accent,
      secondaryContainer: accent.withOpacity(0.2),
      surface: white,
      error: error,
      onPrimary: white,
      onSecondary: white,
      onSurface: nearlyBlack,
      onError: white,
      brightness: Brightness.light,
    );

    return ThemeData(
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: fontName,
      scaffoldBackgroundColor: lightGray,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: fontName,
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: white,
        ),
        iconTheme: IconThemeData(color: white),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: fontName,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightGray,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        hintStyle: const TextStyle(color: gray, fontFamily: fontName),
        labelStyle: const TextStyle(color: darkGray, fontFamily: fontName),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: primary,
        unselectedItemColor: gray,
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        selectedLabelStyle: TextStyle(fontFamily: fontName, fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle: TextStyle(fontFamily: fontName, fontSize: 12),
      ),
      useMaterial3: true,
    );
  }
}
