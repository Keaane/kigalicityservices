import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class AppSemanticColors {
  static const success = Color(0xFF059669);
  static const warning = Color(0xFFD97706);
}

class AppTheme {
  static const _primary = Color(0xFF1E3A5F);
  static const _tertiary = Color(0xFFFBBF24);

  static ColorScheme get _lightColorScheme => ColorScheme.light(
        primary: _primary,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD4E1F0),
        onPrimaryContainer: const Color(0xFF0F2744),
        secondary: const Color(0xFF2D4A6F),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFE8EEF5),
        onSecondaryContainer: const Color(0xFF1A2E47),
        tertiary: _tertiary,
        onTertiary: const Color(0xFF1A1A1A),
        tertiaryContainer: const Color(0xFFFEF3C7),
        onTertiaryContainer: const Color(0xFF422C00),
        error: const Color(0xFFDC2626),
        onError: Colors.white,
        errorContainer: const Color(0xFFFEE2E2),
        onErrorContainer: const Color(0xFF7F1D1D),
        surface: const Color(0xFFF5F7FA),
        onSurface: const Color(0xFF1A1D21),
        onSurfaceVariant: const Color(0xFF5C6370),
        surfaceContainerHighest: Colors.white,
        surfaceContainerLow: const Color(0xFFEBEFF5),
        outline: const Color(0xFF94A3B8),
        outlineVariant: const Color(0xFFE2E8F0),
      );

  static ColorScheme get _darkColorScheme => ColorScheme.dark(
        primary: const Color(0xFF7BA3D4),
        onPrimary: const Color(0xFF0F2744),
        primaryContainer: const Color(0xFF2D4A6F),
        onPrimaryContainer: const Color(0xFFD4E1F0),
        secondary: const Color(0xFF9BB8DE),
        onSecondary: const Color(0xFF1A2E47),
        secondaryContainer: const Color(0xFF1A2E47),
        onSecondaryContainer: const Color(0xFFE8EEF5),
        tertiary: _tertiary,
        onTertiary: const Color(0xFF422C00),
        tertiaryContainer: const Color(0xFF5A4A20),
        onTertiaryContainer: const Color(0xFFFEF3C7),
        error: const Color(0xFFF87171),
        onError: const Color(0xFF7F1D1D),
        errorContainer: const Color(0xFF7F1D1D),
        onErrorContainer: const Color(0xFFFEE2E2),
        surface: const Color(0xFF12171D),
        onSurface: const Color(0xFFE2E8F0),
        onSurfaceVariant: const Color(0xFF94A3B8),
        surfaceContainerHighest: const Color(0xFF1E293B),
        surfaceContainerLow: const Color(0xFF1A2230),
        outline: const Color(0xFF64748B),
        outlineVariant: const Color(0xFF334155),
      );

  static ThemeData _buildTheme(ColorScheme colorScheme, Brightness brightness) {
    final typography = Typography.material2021(
      platform: TargetPlatform.android,
    );
    final baseTextTheme = (brightness == Brightness.dark ? typography.white : typography.black)
        .merge(brightness == Brightness.dark
            ? ThemeData.dark().textTheme
            : ThemeData.light().textTheme);
    final textTheme = baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge?.copyWith(fontWeight: FontWeight.w700),
      displayMedium: baseTextTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700),
      displaySmall: baseTextTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w600),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
      titleLarge: baseTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: baseTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: baseTextTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,

      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerHighest,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.primary,
        selectedColor: colorScheme.surfaceContainerHighest,
        labelStyle: textTheme.labelLarge!,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: const StadiumBorder(),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        elevation: 0,
        backgroundColor: colorScheme.primary,
        indicatorColor: Colors.white,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.tertiary);
          }
          return IconThemeData(color: colorScheme.onPrimary.withValues(alpha: 0.7));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelMedium?.copyWith(
              color: colorScheme.tertiary,
              fontWeight: FontWeight.w600,
            );
          }
          return textTheme.labelMedium?.copyWith(
            color: colorScheme.onPrimary.withValues(alpha: 0.8),
          );
        }),
      ),

      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: colorScheme.onPrimary),
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.light,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ThemeData get theme => _buildTheme(_lightColorScheme, Brightness.light);
  static ThemeData get darkTheme =>
      _buildTheme(_darkColorScheme, Brightness.dark);
}
