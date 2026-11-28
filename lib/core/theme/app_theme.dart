import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design system "Kinetic Clarity" — extraído del lienzo de Stitch
/// (proyecto "Diseño de Interfaz Móvil" / VectorLab AR).
///
/// Estilo: Luminous Spatial Minimalist — fondos slate de espacio profundo,
/// overlays glassmorphic tipo HUD, acentos lumínicos. Pensado para
/// estudiantes neurodivergentes (TDAH): alto contraste, poco ruido visual.
abstract final class AppColors {
  // --- Surface / background ---
  static const surface = Color(0xFF0D1320);
  static const surfaceLowest = Color(0xFF080E1B);
  static const surfaceLow = Color(0xFF161B29);
  static const surfaceContainer = Color(0xFF1A1F2D);
  static const surfaceContainerHigh = Color(0xFF242A38);
  static const surfaceContainerHighest = Color(0xFF2F3543);
  static const surfaceBright = Color(0xFF333948);
  static const surfaceVariant = Color(0xFF2F3543);

  // --- Text ---
  static const onSurface = Color(0xFFDDE2F5);
  static const onSurfaceVariant = Color(0xFFBACAC4);

  // --- Outline ---
  static const outline = Color(0xFF85948F);
  static const outlineVariant = Color(0xFF3B4A45);

  // --- Primary (turquesa lumínico) ---
  static const primary = Color(0xFF46EFCF);
  static const onPrimary = Color(0xFF00382E);
  static const primaryContainer = Color(0xFF00D2B4);
  static const onPrimaryContainer = Color(0xFF005547);

  // --- Secondary (azul periwinkle) ---
  static const secondary = Color(0xFFB4C5FF);
  static const onSecondary = Color(0xFF002A78);
  static const secondaryContainer = Color(0xFF0053DB);
  static const onSecondaryContainer = Color(0xFFCDD7FF);

  // --- Terciario (durazno) ---
  static const tertiary = Color(0xFFFFCBB2);
  static const onTertiary = Color(0xFF552100);
  static const tertiaryContainer = Color(0xFFFFA575);
  static const onTertiaryContainer = Color(0xFF7E3400);

  // --- Error ---
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000A);
}

/// Escala de espaciado del design system (spacing scale: normal).
abstract final class AppSpacing {
  static const xs = 4.0; // 0.25rem
  static const sm = 8.0; // 0.5rem
  static const md = 16.0; // 1rem
  static const lg = 24.0; // 1.5rem
  static const xl = 32.0; // 2rem

  /// Redondeo del design system (ROUND_EIGHT).
  static final BorderRadius radius = BorderRadius.circular(8);
  static final BorderRadius radiusLg = BorderRadius.circular(12);
  static final BorderRadius radiusXl = BorderRadius.circular(16);
}

abstract final class AppTheme {
  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        surfaceContainerLowest: AppColors.surfaceLowest,
        surfaceContainerLow: AppColors.surfaceLow,
        surfaceContainer: AppColors.surfaceContainer,
        surfaceContainerHigh: AppColors.surfaceContainerHigh,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
      ),
    );

    // Tipografía: Plus Jakarta Sans (headlines) + Inter (body/labels).
    final inter = GoogleFonts.interTextTheme(base.textTheme);
    final jakarta = GoogleFonts.plusJakartaSansTextTheme(inter);

    return base.copyWith(
      textTheme: jakarta,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface.withValues(alpha: 0.8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.onSurface,
        titleTextStyle: _jakarta(18, 600, AppColors.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerHigh,
        hintStyle: TextStyle(
          color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 6,
        ),
        border: OutlineInputBorder(
          borderRadius: AppSpacing.radiusXl,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppSpacing.radiusXl,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppSpacing.radiusXl,
          borderSide: BorderSide.none,
        ),
        prefixIconColor: AppColors.onSurfaceVariant,
        suffixIconColor: AppColors.onSurfaceVariant,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.surfaceContainer,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.onPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceContainerHighest,
        contentTextStyle: TextStyle(color: AppColors.onSurface, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.radiusLg),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.surfaceVariant,
        thickness: 1,
      ),
    );
  }

  static TextStyle _jakarta(double size, double weight, Color color) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.values[weight ~/ 100],
      color: color,
    );
  }
}

/// Helpers de tipografía del design system (escala display/headline/body/label).
abstract final class AppText {
  static TextStyle headlineSm({Color color = AppColors.onSurface}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        color: color,
      );

  static TextStyle headlineMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        color: color,
      );

  static TextStyle headlineLgMobile({Color color = AppColors.onSurface}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        letterSpacing: -0.12,
        color: color,
      );

  static TextStyle displayLgMobile({Color color = AppColors.onSurface}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 36 / 30,
        letterSpacing: -0.45,
        color: color,
      );

  static TextStyle bodyLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 26 / 16,
        letterSpacing: -0.08,
        color: color,
      );

  static TextStyle bodyMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 22 / 14,
        color: color,
      );

  static TextStyle bodySm({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 18 / 13,
        letterSpacing: 0.13,
        color: color,
      );

  static TextStyle labelLg({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.28,
        color: color,
      );

  static TextStyle labelMd({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.36,
        color: color,
      );

  static TextStyle labelSm({Color color = AppColors.onSurface}) =>
      GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 14 / 11,
        letterSpacing: 0.44,
        color: color,
      );
}
