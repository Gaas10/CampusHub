import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The CampusHub colour palette from the course book.
///
/// Screens should NOT use these directly. They read colours through
/// `Theme.of(context).colorScheme`, so the whole app can be restyled here.
class AppColors {
  AppColors._();

  static const ink = Color(0xFF0E1726); // text and primary buttons
  static const navy = Color(0xFF1F3A5F); // seed and accent
  static const page = Color(0xFFF7F7F4); // warm white page background
  static const line = Color(0xFFE9E9E4); // thin borders
  static const muted = Color(0xFF6B7280); // secondary text
  static const danger = Color(0xFFB42318); // errors
  static const white = Color(0xFFFFFFFF);
}

/// Spacing in steps of 8, so every screen lines up the same way.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double s = 8;
  static const double m = 16; // screen edges, inside cards
  static const double l = 24; // between sections
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii used across the app.
class AppRadius {
  AppRadius._();

  static const double card = 20;
  static const double input = 14;
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    // Start from the navy seed so Material fills in every colour role,
    // then pin the roles we care about to the exact book colours.
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.ink,
          onPrimary: AppColors.white,
          secondary: AppColors.navy,
          onSecondary: AppColors.white,
          surface: AppColors.white,
          onSurface: AppColors.ink,
          onSurfaceVariant: AppColors.muted,
          surfaceContainerLowest: AppColors.white,
          surfaceContainerLow: AppColors.page,
          outline: AppColors.muted,
          outlineVariant: AppColors.line,
          error: AppColors.danger,
        );

    final textTheme = _textTheme();
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: const BorderSide(color: AppColors.line),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.page,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,

      // Main tab screens have no app bar (their title is in the body).
      // Form and detail screens get a plain white bar with a thin line.
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(bottom: BorderSide(color: AppColors.line)),
      ),

      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: cardShape,
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.ink.withValues(alpha: 0.4),
          disabledForegroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.line, width: 1.5),
          textStyle: textTheme.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.navy,
          minimumSize: const Size(48, 48),
          textStyle: textTheme.labelLarge,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: 18,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        border: _inputBorder(AppColors.line),
        enabledBorder: _inputBorder(AppColors.line),
        focusedBorder: _inputBorder(AppColors.ink, width: 1.5),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.5),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.page,
        side: const BorderSide(color: AppColors.line),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.navy.withValues(alpha: 0.10),
        height: 72,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelSmall),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.ink
                : AppColors.muted,
          ),
        ),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.navy.withValues(alpha: 0.10),
        selectedIconTheme: const IconThemeData(color: AppColors.ink),
        unselectedIconTheme: const IconThemeData(color: AppColors.muted),
        selectedLabelTextStyle: textTheme.labelMedium,
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: AppColors.muted,
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.white,
        elevation: 0,
        shape: StadiumBorder(),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),

      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.ink,
      ),

      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.muted,
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.m),
      ),
    );
  }

  /// Inter everywhere, with large tight titles as in the book.
  static TextTheme _textTheme() {
    // Start from Material 3's default sizes, then tune the ones we use.
    final base = Typography.material2021().black.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );

    final tuned = base.copyWith(
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        height: 1.15,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 1.45),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );

    // Apply Inter last, so google_fonts loads the exact weight of each
    // style (w700 titles get the real bold file, not a faked one).
    return tuned.copyWith(
      displayLarge: _inter(tuned.displayLarge),
      displayMedium: _inter(tuned.displayMedium),
      displaySmall: _inter(tuned.displaySmall),
      headlineLarge: _inter(tuned.headlineLarge),
      headlineMedium: _inter(tuned.headlineMedium),
      headlineSmall: _inter(tuned.headlineSmall),
      titleLarge: _inter(tuned.titleLarge),
      titleMedium: _inter(tuned.titleMedium),
      titleSmall: _inter(tuned.titleSmall),
      bodyLarge: _inter(tuned.bodyLarge),
      bodyMedium: _inter(tuned.bodyMedium),
      bodySmall: _inter(tuned.bodySmall),
      labelLarge: _inter(tuned.labelLarge),
      labelMedium: _inter(tuned.labelMedium),
      labelSmall: _inter(tuned.labelSmall),
    );
  }

  static TextStyle? _inter(TextStyle? style) {
    return style == null ? null : GoogleFonts.inter(textStyle: style);
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.input),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
