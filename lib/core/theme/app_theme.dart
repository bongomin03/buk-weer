import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // =========================================================================
  // DARK MODE - "Midnight Slate"
  // =========================================================================

  // 60% — Base / Background
  // Moving away from pure black to a rich, deep charcoal for elegance.
  static const Color darkBase = Color(0xFF111318);
  static const Color darkSurface =
      Color(0xFF1C1F26); // Slightly lighter card color
  static const Color darkSecondaryBg = Color(0xFF262A34); // Inputs/Dividers

  // 30% — Primary / Supporting
  // A sophisticated Royal Blue instead of standard system blue.
  static const Color darkPrimary = Color(0xFF528BFF);
  static const Color darkTertiary = Color(0xFF34D399); // Soft Emerald (Success)

  // 10% — Accent / Emphasis
  // Muted Coral instead of harsh red for a mature "destructive" or "alert" tone.
  static const Color darkAccent = Color(0xFFFF6B6B);
  static const Color darkAccentAlt = Color(0xFFFFB020); // Golden Amber

  // Text Hierarchy - slightly warmer whites for better readability
  static const Color darkTextPrimary = Color(0xFFECEBED);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextTertiary = Color(0xFF6B7280);

  // =========================================================================
  // LIGHT MODE - "Ceramic & Air"
  // =========================================================================

  // =========================================================================
  // LIGHT MODE - "Soft Silver" (Reduced Glare)
  // =========================================================================

  // 60% — Base / Background
  // Changed from #F8F9FB to a distinct Cool Grey.
  // This absorbs light instead of reflecting it.
  static const Color lightBase = Color(0xFFEFF1F5);

  // Surfaces are no longer #FFFFFF (Pure White).
  // We use "Milk White" to cut the harsh brightness.
  static const Color lightSurface = Color(0xFFFDFFFF);

  // Input fields need to be distinct from the grey background
  static const Color lightSecondaryBg = Color(0xFFE6E8EC);

  // 30% — Primary / Supporting
  // Slightly deeper blue to contrast better with the grey background
  static const Color lightPrimary = Color(0xFF2563EB);
  static const Color lightTertiary =
      Color(0xFF059669); // Emerald (Darker than before)

  // 10% — Accent / Emphasis
  static const Color lightAccent = Color(0xFFDC2626); // Deep Red
  static const Color lightAccentAlt = Color(0xFFD97706); // Burnt Amber

  // Text Hierarchy
  // We go darker on the text to ensure readability on the grey background
  static const Color lightTextPrimary = Color(0xFF111827); // Near Black
  static const Color lightTextSecondary = Color(0xFF4B5563); // Gunmetal
  static const Color lightTextTertiary = Color(0xFF9CA3AF);

  // =========================================================================
  // SEMANTIC COLORS
  // =========================================================================

  static const Color successDark = darkTertiary;
  static const Color successLight = lightTertiary;

  static const Color warningDark = darkAccentAlt;
  static const Color warningLight = lightAccentAlt;

  static const Color errorDark = darkAccent;
  static const Color errorLight = lightAccent;

  // Separators - Subtle and refined
  static const Color separatorDark = Color(0xFF2D3748);
  static const Color separatorLight = Color(0xFFE5E7EB);

  // =========================================================================
  // GLASSMORPHISM & ELEVATION
  // =========================================================================

  // Modern Glass: Less opacity, more blur, thinner borders for "Premium" feel.
  static BoxDecoration get darkGlassDecoration => BoxDecoration(
        color: darkSurface.withOpacity(0.60), // Lower opacity for better blur
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      );

  static BoxDecoration get lightGlassDecoration => BoxDecoration(
        // Increased opacity because background is darker
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white, // Solid white border creates a "cutout" effect
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF94A3B8).withOpacity(0.2), // Darker shadow
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      );

  // =========================================================================
  // SHADOW SYSTEM (Diffused & Soft)
  // =========================================================================
  // Mature design uses larger blur radiuses with lower opacity shadows.

  static List<BoxShadow> get darkElevationLow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get darkElevationMedium => [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get darkElevationHigh => [
        BoxShadow(
          color: Colors.black.withOpacity(0.4),
          blurRadius: 30,
          spreadRadius: -5,
          offset: const Offset(0, 15),
        ),
      ];

  // Light Mode Shadows - Colored shadows (tinted blue) imply "Modern" UI
  static List<BoxShadow> get lightElevationLow => [
        BoxShadow(
          color: const Color(0xFF64748B).withOpacity(0.08),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get lightElevationMedium => [
        BoxShadow(
          color: const Color(0xFF64748B).withOpacity(0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get lightElevationHigh => [
        BoxShadow(
          color: const Color(0xFF64748B).withOpacity(0.15),
          blurRadius: 40,
          spreadRadius: -5,
          offset: const Offset(0, 20),
        ),
      ];

  // Glows
  static List<BoxShadow> darkPrimaryGlow(double opacity) => [
        BoxShadow(
          color: darkPrimary.withOpacity(opacity * 0.3),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> lightPrimaryGlow(double opacity) => [
        BoxShadow(
          color: lightPrimary.withOpacity(opacity * 0.25),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  // =========================================================================
  // THEME DATA - DARK MODE
  // =========================================================================

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBase,
      fontFamily: GoogleFonts.inter().fontFamily,

      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        secondary: darkTertiary,
        tertiary: darkAccent,
        surface: darkSurface,
        surfaceContainerHighest: darkSecondaryBg,
        onPrimary: Colors.white,
        onSurface: darkTextPrimary,
        error: errorDark,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: darkBase,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: darkTextPrimary,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(
          color:
              darkTextPrimary, // White icons are cleaner than colored ones in headers
          size: 24,
        ),
      ),

      // Tweaked TextTheme for "Elegant" spacing
      textTheme: TextTheme(
        displayLarge: GoogleFonts.inter(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: darkTextPrimary,
          letterSpacing: -1.2, // Tighter tracking for large text = Modern
          height: 1.1,
        ),
        displayMedium: GoogleFonts.inter(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: darkTextPrimary,
          letterSpacing: -1,
          height: 1.2,
        ),
        displaySmall: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: darkTextPrimary,
          letterSpacing: -0.8,
          height: 1.3,
        ),
        headlineLarge: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkTextPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: darkTextPrimary,
          letterSpacing: -0.5,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: darkTextPrimary,
          letterSpacing: -0.2,
          height: 1.5, // Relaxed height = Elegant readability
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: darkTextSecondary, // Muted body text
          letterSpacing: -0.1,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: darkTextTertiary,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: darkTextPrimary,
          letterSpacing: 0.1,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSecondaryBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), // Modern curve
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: darkPrimary, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          color: darkTextTertiary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),

      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          // We add a subtle border to separate the card from the grey background
          side: const BorderSide(color: Color(0xFFE2E4E7)),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: darkBase,
        selectedItemColor: darkPrimary,
        unselectedItemColor: darkTextTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: separatorDark,
        thickness: 1,
      ),
    );
  }

  // =========================================================================
  // THEME DATA - LIGHT MODE
  // =========================================================================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBase,
      fontFamily: GoogleFonts.inter().fontFamily,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        secondary: lightTertiary,
        tertiary: lightAccent,
        surface: lightSurface,
        surfaceContainerHighest: lightSecondaryBg,
        onSecondary: Colors.white,
        onSurface: lightTextPrimary,
        error: errorLight,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightBase,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: lightTextPrimary,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(
          color: lightTextPrimary, // Dark icons on light bg
          size: 24,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.inter(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: lightTextPrimary,
          letterSpacing: -1.2,
          height: 1.1,
        ),
        displayMedium: GoogleFonts.inter(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: lightTextPrimary,
          letterSpacing: -1,
          height: 1.2,
        ),
        displaySmall: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: lightTextPrimary,
          letterSpacing: -0.8,
          height: 1.3,
        ),
        headlineLarge: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: lightTextPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: lightTextPrimary,
          letterSpacing: -0.5,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: lightTextPrimary,
          letterSpacing: -0.2,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: lightTextSecondary,
          letterSpacing: -0.1,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: lightTextTertiary,
          height: 1.4,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: lightTextPrimary,
          letterSpacing: 0.1,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSecondaryBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightPrimary, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          color: lightTextTertiary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: separatorLight),
        ),
        shadowColor: const Color(0xFF64748B).withOpacity(0.1),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: lightSurface,
        selectedItemColor: lightPrimary,
        unselectedItemColor: lightTextTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        selectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: separatorLight,
        thickness: 1,
      ),
    );
  }

  // =========================================================================
  // THEME-AWARE HELPER METHODS (Kept Identical)
  // =========================================================================

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color background(bool isDark) => isDark ? darkBase : lightBase;
  static Color surface(bool isDark) => isDark ? darkSurface : lightSurface;
  static Color secondaryBg(bool isDark) =>
      isDark ? darkSecondaryBg : lightSecondaryBg;

  static Color primary(bool isDark) => isDark ? darkPrimary : lightPrimary;
  static Color accent(bool isDark) => isDark ? darkAccent : lightAccent;
  static Color accentAlt(bool isDark) =>
      isDark ? darkAccentAlt : lightAccentAlt;
  static Color tertiary(bool isDark) => isDark ? darkTertiary : lightTertiary;

  static Color textPrimary(bool isDark) =>
      isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;
  static Color textTertiary(bool isDark) =>
      isDark ? darkTextTertiary : lightTextTertiary;

  static Color separator(bool isDark) =>
      isDark ? separatorDark : separatorLight;

  static List<BoxShadow> elevationLow(bool isDark) =>
      isDark ? darkElevationLow : lightElevationLow;
  static List<BoxShadow> elevationMedium(bool isDark) =>
      isDark ? darkElevationMedium : lightElevationMedium;
  static List<BoxShadow> elevationHigh(bool isDark) =>
      isDark ? darkElevationHigh : lightElevationHigh;

  static BoxDecoration glassCard(bool isDark) =>
      isDark ? darkGlassDecoration : lightGlassDecoration;

  static List<BoxShadow> primaryGlow(bool isDark, [double opacity = 1.0]) =>
      isDark ? darkPrimaryGlow(opacity) : lightPrimaryGlow(opacity);

  static Color success(bool isDark) => isDark ? successDark : successLight;
  static Color warning(bool isDark) => isDark ? warningDark : warningLight;
  static Color error(bool isDark) => isDark ? errorDark : errorLight;

  static String get fontFamily => GoogleFonts.inter().fontFamily!;
}
