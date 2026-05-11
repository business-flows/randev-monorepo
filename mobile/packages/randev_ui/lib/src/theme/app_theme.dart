import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// RandevTheme - Comprehensive theming system with dynamic brand colors
class RandevTheme {
  RandevTheme._();

  // ─── Default Brand Colors ──────────────────────────────────────────

  static const Color _defaultPrimary = Color(0xFF6C63FF);
  static const Color _defaultSecondary = Color(0xFF00BFA6);
  static const Color _defaultAccent = Color(0xFFFF6584);
  static const Color _defaultBackground = Color(0xFFF8F9FA);
  static const Color _defaultSurface = Color(0xFFFFFFFF);
  static const Color _defaultError = Color(0xFFE53935);

  // ─── Booking Status Colors ─────────────────────────────────────────

  static const Color pendingColor = Color(0xFFFFA000);
  static const Color confirmedColor = Color(0xFF1976D2);
  static const Color completedColor = Color(0xFF388E3C);
  static const Color cancelledColor = Color(0xFFD32F2F);
  static const Color noShowColor = Color(0xFF757575);
  static const Color inProgressColor = Color(0xFF7B1FA2);

  // ─── Time Slot Colors ──────────────────────────────────────────────

  static const Color slotAvailable = Color(0xFFE8F5E9);
  static const Color slotAvailableBorder = Color(0xFF4CAF50);
  static const Color slotBooked = Color(0xFFFFEBEE);
  static const Color slotBookedBorder = Color(0xFFEF5350);
  static const Color slotSelected = Color(0xFFE3F2FD);
  static const Color slotSelectedBorder = Color(0xFF2196F3);
  static const Color slotUnavailable = Color(0xFFF5F5F5);
  static const Color slotUnavailableText = Color(0xFF9E9E9E);

  // ─── Light Theme ───────────────────────────────────────────────────

  static ThemeData lightTheme({BrandColors? brand}) {
    final colors = brand ?? defaultBrand;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        secondary: colors.secondary,
        error: _defaultError,
        surface: _defaultSurface,
        surfaceTint: colors.primary.withOpacity(0.05),
      ),
      scaffoldBackgroundColor: _defaultBackground,
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: _defaultSurface,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: _defaultSurface,
        foregroundColor: Colors.black87,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: _defaultSurface,
        selectedItemColor: colors.primary,
        unselectedItemColor: Colors.grey.shade400,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      textTheme: _buildTextTheme(brightness: Brightness.light),
      inputDecorationTheme: _buildInputDecorationTheme(colors.primary),
      elevatedButtonTheme: _buildElevatedButtonTheme(colors.primary),
      outlinedButtonTheme: _buildOutlinedButtonTheme(colors.primary),
      textButtonTheme: _buildTextButtonTheme(colors.primary),
      chipTheme: _buildChipTheme(colors.primary),
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade200,
        thickness: 1,
      ),
      tabBarTheme: TabBarTheme(
        labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w400),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ─── Dark Theme ────────────────────────────────────────────────────

  static ThemeData darkTheme({BrandColors? brand}) {
    final colors = brand ?? defaultBrand;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: Brightness.dark,
        secondary: colors.secondary,
        error: _defaultError,
        surface: const Color(0xFF1E1E2E),
      ),
      scaffoldBackgroundColor: const Color(0xFF12121A),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: const Color(0xFF1E1E2E),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFF1E1E2E),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E2E),
        selectedItemColor: _defaultPrimary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      textTheme: _buildTextTheme(brightness: Brightness.dark),
      inputDecorationTheme: _buildInputDecorationTheme(colors.primary),
      elevatedButtonTheme: _buildElevatedButtonTheme(colors.primary),
      outlinedButtonTheme: _buildOutlinedButtonTheme(colors.primary),
      textButtonTheme: _buildTextButtonTheme(colors.primary),
      chipTheme: _buildChipTheme(colors.primary),
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade800,
        thickness: 1,
      ),
    );
  }

  // ─── Text Theme ────────────────────────────────────────────────────

  static TextTheme _buildTextTheme({required Brightness brightness}) {
    final color = brightness == Brightness.light ? Colors.black87 : Colors.white;

    return GoogleFonts.poppinsTextTheme(
      TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
        displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: color),
        headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: color),
        headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color),
        headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color),
        titleLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: color),
        titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: color),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: color.withOpacity(0.8)),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: color.withOpacity(0.6)),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
      ),
    );
  }

  // ─── Input Decoration ──────────────────────────────────────────────

  static InputDecorationTheme _buildInputDecorationTheme(Color primary) {
    return InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _defaultError, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _defaultError, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  // ─── Button Themes ─────────────────────────────────────────────────

  static ElevatedButtonThemeData _buildElevatedButtonTheme(Color primary) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: primary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme(Color primary) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: BorderSide(color: primary.withOpacity(0.3)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme(Color primary) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static ChipThemeData _buildChipTheme(Color primary) {
    return ChipThemeData(
      backgroundColor: Colors.grey.shade100,
      selectedColor: primary.withOpacity(0.15),
      labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  // ─── Brand Colors ──────────────────────────────────────────────────

  static BrandColors get defaultBrand => BrandColors(
        primary: _defaultPrimary,
        secondary: _defaultSecondary,
        accent: _defaultAccent,
      );

  static BrandColors brandFromHex(String primaryHex) {
    final primary = Color(int.parse('FF${primaryHex.replaceAll('#', '')}', radix: 16));
    return BrandColors(
      primary: primary,
      secondary: _defaultSecondary,
      accent: _defaultAccent,
    );
  }
}

// ─── Brand Colors ───────────────────────────────────────────────────

class BrandColors {
  final Color primary;
  final Color secondary;
  final Color accent;

  const BrandColors({
    required this.primary,
    required this.secondary,
    required this.accent,
  });
}
