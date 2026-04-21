import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────────────────────
/// Brandy Design System
///
/// Palette: Cream / Off-White backgrounds, Deep Gray nav,
///          Muted Brown/Tan accents, Mint Green active states.
/// Typography: Rounded serif display (Playfair Display),
///             Geometric sans titles (DM Sans),
///             Modern sans body (Inter).
/// ─────────────────────────────────────────────────────────────

class BrandyColors {
  BrandyColors._();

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

class BrandyTypography {
  BrandyTypography._();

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
    color: BrandyColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle displayMedium = const TextStyle(
    fontFamily: displayFamily,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: BrandyColors.textPrimary,
  );

  static TextStyle titleLarge = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: BrandyColors.textPrimary,
    letterSpacing: -0.2,
  );

  static TextStyle titleMedium = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: BrandyColors.textPrimary,
  );

  static TextStyle titleSmall = const TextStyle(
    fontFamily: titleFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: BrandyColors.textSecondary,
  );

  static TextStyle bodyLarge = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: BrandyColors.textPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: BrandyColors.textSecondary,
    height: 1.5,
  );

  static TextStyle bodySmall = const TextStyle(
    fontFamily: bodyFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: BrandyColors.textMuted,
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
    color: BrandyColors.textPrimary,
  );
}

class BrandyTheme {
  BrandyTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: BrandyColors.cream,
      fontFamily: BrandyTypography.bodyFamily,

      colorScheme: const ColorScheme.light(
        primary: BrandyColors.mintGreenDark,
        onPrimary: Colors.white,
        secondary: BrandyColors.brownTan,
        onSecondary: Colors.white,
        surface: BrandyColors.cardBackground,
        onSurface: BrandyColors.textPrimary,
        error: BrandyColors.error,
        onError: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: BrandyColors.cream,
        foregroundColor: BrandyColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: BrandyTypography.displayMedium,
        iconTheme: const IconThemeData(color: BrandyColors.textSecondary),
      ),

      cardTheme: CardThemeData(
        color: BrandyColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: BrandyColors.cardBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BrandyColors.offWhite,
        hintStyle: BrandyTypography.bodyMedium.copyWith(color: BrandyColors.textMuted),
        labelStyle: BrandyTypography.bodyMedium,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BrandyColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BrandyColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BrandyColors.mintGreenDark, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BrandyColors.error),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BrandyColors.navBar,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: BrandyTypography.buttonText,
          elevation: 0,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BrandyColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          side: const BorderSide(color: BrandyColors.cardBorder),
          textStyle: BrandyTypography.buttonText,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: BrandyColors.mintGreenDark,
          textStyle: BrandyTypography.buttonText,
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: BrandyColors.divider,
        thickness: 1,
        space: 1,
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: BrandyColors.navBar,
        contentTextStyle: BrandyTypography.bodyMedium.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: BrandyColors.navBar,
        selectedItemColor: BrandyColors.mintGreen,
        unselectedItemColor: BrandyColors.navInactive,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showUnselectedLabels: true,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: BrandyColors.mintGreenDark,
        linearTrackColor: BrandyColors.offWhite,
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: BrandyTypography.bodyMedium,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: BrandyColors.offWhite,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: BrandyColors.cardBorder),
          ),
        ),
      ),
    );
  }
}
