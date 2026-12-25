import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Neutral Grey Academic Palette (aligned with Question Paper Allocation UI)
  static const Color primaryNavy = Color(0xFF334155); // Slate-Grey Primary
  static const Color secondaryTeal = Color(0xFF52525B); // Neutral Zinc 600
  static const Color primaryGreen = Color(0xFF334155); // Restrained Slate Primary
  static const Color primaryGreenDark = Color(0xFF1E293B); // Charcoal Dark
  static const Color primaryGreenLight = Color(0xFFF4F4F5); // Zinc 100 tint
  static const Color navyLight = Color(0xFFE5E7EB); // Plain light grey bar/header

  // Semantic Accents (restrained, sober)
  static const Color accentAmber = Color(0xFF92400E); // Muted Amber
  static const Color accentAmberLight = Color(0xFFFFFBEB); // Soft Amber tint
  static const Color surplusGreen = Color(0xFF166534); // Muted Forest Green
  static const Color shortfallRed = Color(0xFF991B1B); // Muted Crimson
  static const Color blue25x = Color(0xFF1D4ED8); // Classic link blue
  static const Color purple30x = Color(0xFF475569); // Slate 600

  // Backgrounds & Surfaces
  static const Color bgLight = Color(0xFFF4F4F5); // Zinc 100 canvas
  static const Color backgroundLight = bgLight;
  static const Color cardLight = Colors.white;
  static const Color textDark = Color(0xFF27272A); // Zinc 800
  static const Color textMuted = Color(0xFF52525B); // Zinc 600
  static const Color borderLight = Color(0xFFD4D4D8); // Zinc 300 1px border

  // Dark Mode
  static const Color bgDark = Color(0xFF18181B);
  static const Color cardDark = Color(0xFF27272A);
  static const Color textLight = Color(0xFFF4F4F5);
  static const Color textMutedDark = Color(0xFFA1A1AA);
  static const Color borderDark = Color(0xFF3F3F46);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: bgLight,
      colorScheme: const ColorScheme.light(
        primary: primaryNavy,
        secondary: secondaryTeal,
        surface: cardLight,
        error: shortfallRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navyLight,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: borderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Color(0xFFA1A1AA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Color(0xFFA1A1AA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: primaryNavy, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: borderLight, width: 1),
        ),
        backgroundColor: Colors.white,
        selectedColor: navyLight,
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textDark,
          backgroundColor: navyLight,
          side: const BorderSide(color: Color(0xFFA1A1AA), width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: navyLight,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textDark,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textMuted,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        indicatorColor: navyLight,
        selectedLabelTextStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: textDark,
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textMuted,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      brightness: Brightness.dark,
      fontFamily: GoogleFonts.inter().fontFamily,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFA1A1AA),
        secondary: Color(0xFF71717A),
        surface: cardDark,
        error: shortfallRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cardDark,
        foregroundColor: textLight,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: borderDark, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF18181B),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: Color(0xFFA1A1AA), width: 1.5),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: cardDark,
        indicatorColor: Color(0xFF3F3F46),
        elevation: 0,
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: cardDark,
        indicatorColor: Color(0xFF3F3F46),
      ),
    );
  }
}
