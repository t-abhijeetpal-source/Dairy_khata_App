import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ---------------------------------------------------------------------------
// Brand & layout tokens (8dp grid)
// ---------------------------------------------------------------------------

/// App-wide UI font: **Plus Jakarta Sans** — clear, modern, works well for
/// fintech / productivity UIs and pairs with the mint brand palette.

/// Reference brand mint from design: #92dee0
abstract final class AppColors {
  static const Color brandMint = Color(0xFF92DEE0);

  /// Hero / splash gradient top (harmonized with brand)
  static const Color splashSkyTop = Color(0xFF7FD4DB);
  static const Color splashSkyMid = Color(0xFF92DEE0);

  /// Optional backdrop when composing UI near the splash video area.
  static const Color splashVideoBackdrop = Color(0xFF317A94);

  static const LinearGradient subtleHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE8FAFB),
      Color(0xFFF5FAFA),
    ],
  );
}

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double full = 999;
}

TextTheme _textTheme(ColorScheme scheme, Brightness brightness) {
  final base = brightness == Brightness.light
      ? Typography.material2021(platform: TargetPlatform.android).black
      : Typography.material2021(platform: TargetPlatform.android).white;

  return base.copyWith(
    displayLarge: base.displayLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.15,
    ),
    displayMedium: base.displayMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
    ),
    headlineLarge: base.headlineLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.35,
      height: 1.2,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.25,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.3,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.35,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      height: 1.35,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.4,
    ),
    bodyLarge: base.bodyLarge?.copyWith(
      height: 1.45,
      color: scheme.onSurface,
    ),
    bodyMedium: base.bodyMedium?.copyWith(
      height: 1.45,
      color: scheme.onSurface,
    ),
    bodySmall: base.bodySmall?.copyWith(
      height: 1.4,
      color: scheme.onSurfaceVariant,
    ),
    labelLarge: base.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
    ),
  );
}

ColorScheme _lightScheme() {
  final generated = ColorScheme.fromSeed(
    seedColor: AppColors.brandMint,
    brightness: Brightness.light,
  );
  // Slightly deeper primary for controls; keep mint in containers/accents.
  return generated.copyWith(
    primary: const Color(0xFF1B6F72),
    onPrimary: const Color(0xFFFFFFFF),
    primaryContainer: const Color(0xFFB8ECEE),
    onPrimaryContainer: const Color(0xFF002022),
    secondary: const Color(0xFF5C5850),
    onSecondary: const Color(0xFFFFFFFF),
    secondaryContainer: const Color(0xFFE8E2D6),
    onSecondaryContainer: const Color(0xFF1B1C18),
    tertiary: const Color(0xFF4A635E),
    onTertiary: const Color(0xFFFFFFFF),
    tertiaryContainer: const Color(0xFFCCE8E2),
    onTertiaryContainer: const Color(0xFF05201B),
    surface: const Color(0xFFF8FAFA),
    onSurface: const Color(0xFF191C1C),
    surfaceContainerLow: const Color(0xFFF2F7F7),
    surfaceContainer: const Color(0xFFEEF3F3),
    surfaceContainerHigh: const Color(0xFFE8EDEE),
    surfaceContainerHighest: const Color(0xFFE3E8E9),
    error: generated.error,
    onError: generated.onError,
    outline: const Color(0xFF6F7979),
    outlineVariant: const Color(0xFFBFC8C8),
  );
}

ColorScheme _darkScheme() {
  final generated = ColorScheme.fromSeed(
    seedColor: AppColors.brandMint,
    brightness: Brightness.dark,
  );
  return generated.copyWith(
    primary: const Color(0xFF92DEE0),
    onPrimary: const Color(0xFF003739),
    primaryContainer: const Color(0xFF005154),
    onPrimaryContainer: const Color(0xFFB8F1F3),
    secondary: const Color(0xFFCBC6BF),
    onSecondary: const Color(0xFF32312C),
    secondaryContainer: const Color(0xFF494743),
    onSecondaryContainer: const Color(0xFFE8E2D6),
    surface: const Color(0xFF0E1414),
    onSurface: const Color(0xFFE0E3E2),
    surfaceContainerLow: const Color(0xFF121A1A),
    surfaceContainer: const Color(0xFF171F1F),
    surfaceContainerHigh: const Color(0xFF1C2525),
    surfaceContainerHighest: const Color(0xFF263030),
    outline: const Color(0xFF899392),
    outlineVariant: const Color(0xFF3F4949),
  );
}

ThemeData _themeFromScheme(ColorScheme scheme, Brightness brightness) {
  final baseTypography = _textTheme(scheme, brightness);
  final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTypography);
  final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
  final scriptFallback = GoogleFonts.notoSansDevanagari().fontFamily;
  final isLight = brightness == Brightness.light;

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    brightness: brightness,
    fontFamily: fontFamily,
    fontFamilyFallback:
        scriptFallback != null ? <String>[scriptFallback] : null,
    scaffoldBackgroundColor: scheme.surface,
    visualDensity: VisualDensity.standard,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: isLight ? 1.5 : 2,
      shadowColor: scheme.shadow.withValues(alpha: isLight ? 0.08 : 0.25),
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: scheme.surfaceTint.withValues(alpha: isLight ? 0.35 : 0.2),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
    ),
    cardTheme: CardThemeData(
      elevation: isLight ? 0.5 : 1,
      shadowColor: scheme.shadow.withValues(alpha: isLight ? 0.12 : 0.35),
      surfaceTintColor: scheme.surfaceTint.withValues(alpha: 0.12),
      color: scheme.surfaceContainerLow,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 3,
      shadowColor: scheme.shadow.withValues(alpha: 0.08),
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer.withValues(alpha: isLight ? 0.9 : 0.55),
      surfaceTintColor: Colors.transparent,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: scheme.primary,
          );
        }
        return textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: scheme.primary, size: 24);
        }
        return IconThemeData(color: scheme.onSurfaceVariant, size: 24);
      }),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 2,
      focusElevation: 4,
      hoverElevation: 3,
      highlightElevation: 3,
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: isLight ? 1 : 0,
        shadowColor: scheme.shadow.withValues(alpha: 0.18),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ).copyWith(
        elevation: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.pressed)) return 0.0;
          if (s.contains(WidgetState.disabled)) return 0.0;
          return isLight ? 1.0 : 0.0;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.55)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: isLight ? 0.55 : 0.4),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.sm)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        final c = states.contains(WidgetState.error)
            ? scheme.error
            : states.contains(WidgetState.focused)
                ? scheme.primary
                : scheme.onSurfaceVariant;
        return GoogleFonts.plusJakartaSans(
          color: c,
          fontWeight: FontWeight.w500,
          fontSize: textTheme.bodyMedium?.fontSize,
        );
      }),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.primary,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
    ),
    dialogTheme: DialogThemeData(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: scheme.surfaceTint.withValues(alpha: 0.08),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onInverseSurface),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.5),
      thickness: 1,
      space: AppSpacing.md,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
      ),
      showDragHandle: true,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      backgroundColor: scheme.surfaceContainerHighest,
      labelStyle: textTheme.labelMedium!,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.primaryContainer.withValues(alpha: 0.5),
      circularTrackColor: scheme.primaryContainer.withValues(alpha: 0.5),
    ),
    iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}

/// Material 3 light theme — brand reference #92DEE0.
ThemeData buildAppLightTheme() => _themeFromScheme(_lightScheme(), Brightness.light);

/// Material 3 dark theme (optional, matches notifier).
ThemeData buildAppDarkTheme() => _themeFromScheme(_darkScheme(), Brightness.dark);
