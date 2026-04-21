import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────────────────────
/// OddCreator Design System
///
/// Palette: Cream / Off-White backgrounds, Deep Gray nav,
///          Muted Brown/Tan accents, Mint Green active states.
/// Typography: Rounded serif display (Playfair Display),
///             Geometric sans titles (DM Sans),
///             Modern sans body (Inter).
/// ─────────────────────────────────────────────────────────────

class OddCreatorColors {
  OddCreatorColors._();

  // ── Backgrounds ──
  static const Color cream          = Color(0xFFFAF7F2);
  static const Color offWhite       = Color(0xFFF5F0E8);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // ── Navigation ──
  static const Color navBar         = Color(0xFF2D2D2D);
  static const Color navBarSurface  = Color(0xFF383838);
  static const Color navInactive    = Color(0xFF8A8A8A);
  static const Color mintGreen      = Color(0xFFB8E6C8);
  static const Color mintGreenDark  = Color(0xFF6BBF8A);

  // ── Text ──
  static const Color textPrimary    = Color(0xFF3D3329);
  static const Color textSecondary  = Color(0xFF7A6E5D);
  static const Color textMuted      = Color(0xFFA89C8C);

  // ── Accents ──
  static const Color brownTan       = Color(0xFFC4A882);
  static const Color brownTanLight  = Color(0xFFE8D9C5);
  static const Color cardBorder     = Color(0xFFE0D5C7);
  static const Color divider        = Color(0xFFEDE6DB);

  // ── Semantic ──
  static const Color error          = Color(0xFFCD5C5C);
  static const Color success        = Color(0xFF6BBF8A);
  static const Color info           = Color(0xFF7EB8C9);

  // ── Chart ──
  static const Color chartLine      = Color(0xFF6BBF8A);
  static const Color chartFill      = Color(0x336BBF8A);
}

class OddCreatorTypography {
  OddCreatorTypography._();

  // Rounded Serif — Display / AppBar headers
  static const String displayFamily = 'Playfair Display';
  // Geometric sans — Section titles, card headers
  static const String titleFamily   = 'DM Sans';
  // Modern sans — Body text, buttons, UI labels
  static const String bodyFamily    = 'Inter';

  static TextStyle displayLarge = const TextStyle(
    fontFamily: displayFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: OddCreatorColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle displayMedium = const TextStyle(
    fontFamily: displayFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: OddCreatorColors.textPrimary,
  );

  static TextStyle titleLarge = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: OddCreatorColors.textPrimary,
    letterSpacing: -0.2,
  );

  static TextStyle titleMedium = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: OddCreatorColors.textPrimary,
  );

  static TextStyle titleSmall = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: OddCreatorColors.textSecondary,
  );

  static TextStyle bodyLarge = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: OddCreatorColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: OddCreatorColors.textSecondary,
    height: 1.5,
  );

  static TextStyle bodySmall = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: OddCreatorColors.textMuted,
  );

  static TextStyle buttonText = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static TextStyle stat = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: OddCreatorColors.textPrimary,
  );
}

class OddCreatorTheme {
  OddCreatorTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: OddCreatorColors.cream,
      fontFamily: OddCreatorTypography.bodyFamily,

      colorScheme: const ColorScheme.light(
        primary: OddCreatorColors.mintGreenDark,
        onPrimary: Colors.white,
        secondary: OddCreatorColors.brownTan,
        onSecondary: Colors.white,
        surface: OddCreatorColors.cardBackground,
        onSurface: OddCreatorColors.textPrimary,
        error: OddCreatorColors.error,
        onError: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: OddCreatorColors.cream,
        foregroundColor: OddCreatorColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: OddCreatorTypography.displayMedium,
        iconTheme: const IconThemeData(color: OddCreatorColors.textSecondary),
      ),

      cardTheme: CardThemeData(
        color: OddCreatorColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: OddCreatorColors.cardBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OddCreatorColors.offWhite,
        hintStyle: OddCreatorTypography.bodyMedium.copyWith(color: OddCreatorColors.textMuted),
        labelStyle: OddCreatorTypography.bodyMedium,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: OddCreatorColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: OddCreatorColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: OddCreatorColors.mintGreenDark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: OddCreatorColors.error),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: OddCreatorColors.navBar,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: OddCreatorTypography.buttonText,
          elevation: 0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: OddCreatorColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: const BorderSide(color: OddCreatorColors.cardBorder),
          textStyle: OddCreatorTypography.buttonText,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: OddCreatorColors.mintGreenDark,
          textStyle: OddCreatorTypography.buttonText,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: OddCreatorColors.divider,
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: OddCreatorColors.navBar,
        contentTextStyle: OddCreatorTypography.bodyMedium.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: OddCreatorColors.navBar,
        selectedItemColor: OddCreatorColors.mintGreen,
        unselectedItemColor: OddCreatorColors.navInactive,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showUnselectedLabels: true,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: OddCreatorColors.mintGreenDark,
        linearTrackColor: OddCreatorColors.offWhite,
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: OddCreatorTypography.bodyMedium,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: OddCreatorColors.offWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: OddCreatorColors.cardBorder),
          ),
        ),
      ),
    );
  }
}
