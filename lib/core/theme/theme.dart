import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF0A0E21);
  static const Color cardBackground = Color(
    0x1F111827,
  ); // Dark semi-transparent
  static const Color glassBackground = Color(0x14FFFFFF); // Bright translucent
  static const Color glassBorder = Color(0x26FFFFFF); // Glowing thin border

  static const Color primaryAccent = Color(0xFF7B2CBF); // Nebula Purple
  static const Color secondaryAccent = Color(0xFF3A86C8); // Stellar Blue
  static const Color highlight = Color(0xFFFFD166); // Stardust Gold

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0B3C6);
  static const Color textMuted = Color(0xFF676A86);

  static const Color success = Color(0xFF06D6A0);
  static const Color error = Color(0xFFEF476F);

  static const LinearGradient cosmicGradient = LinearGradient(
    colors: [Color(0xFF0A0E21), Color(0xFF1A1235), Color(0xFF0A0E21)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [primaryAccent, secondaryAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [highlight, Color(0xFFF39C12)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primaryAccent,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryAccent,
        secondary: AppColors.secondaryAccent,
        surface: AppColors.cardBackground,
        background: AppColors.background,
        error: AppColors.error,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: AppColors.textSecondary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: AppColors.textSecondary,
        ),
        labelLarge: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          color: AppColors.textMuted,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.glassBorder, width: 0.8),
        ),
        elevation: 0,
      ),
    );
  }
}

// Glassmorphism helper values
class GlassConfig {
  static const double blurX = 15.0;
  static const double blurY = 15.0;

  static BoxDecoration decoration({
    Color color = AppColors.glassBackground,
    double borderRadius = 16.0,
    Color borderColor = AppColors.glassBorder,
    double borderWidth = 0.8,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: shadows,
    );
  }

  static Widget blur({required Widget child, double borderRadius = 16.0}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurX, sigmaY: blurY),
        child: child,
      ),
    );
  }
}

// Glowing dropshadow effects
List<BoxShadow> glowShadow({
  Color color = AppColors.primaryAccent,
  double radius = 10.0,
  double opacity = 0.3,
}) {
  return [
    BoxShadow(
      color: color.withOpacity(opacity),
      blurRadius: radius,
      spreadRadius: radius * 0.1,
    ),
  ];
}
