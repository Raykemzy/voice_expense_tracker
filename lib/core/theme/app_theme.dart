import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The core colour palette.
abstract final class AppColors {
  // ── Light Theme Tones (warm parchment → deep cocoa) ──
  static const Color surfaceLight        = Color(0xFFF9EEE2); // primary bg
  static const Color surfaceDimLight     = Color(0xFFEDE0D1); // cards / elevated
  static const Color surfaceBrightLight  = Color(0xFFFFF8F0); // sheets / modals
  static const Color textPrimaryLight    = Color(0xFF2C1A0E);
  static const Color textSecondaryLight  = Color(0xFF6B5344);
  static const Color textTertiaryLight   = Color(0xFF9C8878);

  // ── Dark Theme Tones (deep charcoal → muted warm grey) ──
  static const Color surfaceDark         = Color(0xFF1E1A17); // primary bg
  static const Color surfaceDimDark      = Color(0xFF2D2724); // cards / elevated
  static const Color surfaceBrightDark   = Color(0xFF38312E); // sheets / modals
  static const Color textPrimaryDark     = Color(0xFFEBE0D8);
  static const Color textSecondaryDark   = Color(0xFFB5A9A0);
  static const Color textTertiaryDark    = Color(0xFF8C8077);

  // ── Shared Accents & Status ──
  static const Color accent              = Color(0xFFBF6B3F);
  static const Color accentLight         = Color(0xFFD9956C);
  static const Color accentDark          = Color(0xFF8F4A28);

  static const Color success             = Color(0xFF5B8C5A);
  static const Color warning             = Color(0xFFD4A745);
  static const Color error               = Color(0xFFBF4040);

  static const Color dividerLight        = Color(0x1A2C1A0E);
  static const Color dividerDark         = Color(0x1AEBE0D8);
  
  static const Color shadowLight         = Color(0x142C1A0E);
  static const Color shadowDark          = Color(0x33000000);
}

/// Corner radii used across the app.
abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double full = 999;
}

/// Consistent spacing scale (multiples of 4).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 16;
  static const double lg  = 24;
  static const double xl  = 32;
  static const double xxl = 48;
}

/// Utility class for generating light and dark themes.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    
    // Core colors based on brightness
    final surfaceColor = isLight ? AppColors.surfaceLight : AppColors.surfaceDark;
    final surfaceDimColor = isLight ? AppColors.surfaceDimLight : AppColors.surfaceDimDark;
    final surfaceBrightColor = isLight ? AppColors.surfaceBrightLight : AppColors.surfaceBrightDark;
    
    final textPrimary = isLight ? AppColors.textPrimaryLight : AppColors.textPrimaryDark;
    final textSecondary = isLight ? AppColors.textSecondaryLight : AppColors.textSecondaryDark;
    final textTertiary = isLight ? AppColors.textTertiaryLight : AppColors.textTertiaryDark;
    
    final dividerColor = isLight ? AppColors.dividerLight : AppColors.dividerDark;

    final textTheme = GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: -0.3,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textPrimary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textSecondary,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: textTertiary,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: surfaceColor,
      
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.accent,
        onPrimary: Colors.white,
        secondary: AppColors.accentLight,
        onSecondary: AppColors.textPrimaryLight,
        error: AppColors.error,
        onError: Colors.white,
        surface: surfaceColor,
        onSurface: textPrimary,
        surfaceContainerHighest: surfaceDimColor,
      ),

      textTheme: textTheme,

      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: textPrimary),
      ),

      cardTheme: CardThemeData(
        color: surfaceBrightColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: dividerColor),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceBrightColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          color: textTertiary,
          fontSize: 14,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 0,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? AppColors.textPrimaryLight : AppColors.surfaceBrightDark,
        contentTextStyle: GoogleFonts.inter(
          color: isLight ? AppColors.surfaceBrightLight : AppColors.textPrimaryDark,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
