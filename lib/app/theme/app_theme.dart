import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.actionPrimary,
      onPrimary: colors.actionOnPrimary,
      secondary: colors.actionSecondary,
      onSecondary: colors.textPrimary,
      error: colors.statusError,
      onError: colors.statusErrorSurface,
      errorContainer: colors.statusErrorSurface,
      onErrorContainer: colors.statusError,
      surface: colors.surfacePrimary,
      onSurface: colors.textPrimary,
      surfaceContainerLowest: colors.backgroundPrimary,
      surfaceContainerLow: colors.backgroundSecondary,
      surfaceContainer: colors.surfacePrimary,
      surfaceContainerHigh: colors.surfaceSecondary,
      surfaceContainerHighest: colors.surfaceSecondary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.borderStrong,
      outlineVariant: colors.borderDefault,
      inverseSurface: colors.actionPrimary,
      onInverseSurface: colors.textInverse,
      inversePrimary: colors.actionOnPrimary,
      surfaceTint: Colors.transparent,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppConstants.fontFamily,
      scaffoldBackgroundColor: colors.backgroundPrimary,
      disabledColor: colors.actionDisabled,
      dividerColor: colors.borderDefault,
      extensions: [colors],
    );
    // Caption and Label/Small share metrics, but have different weights.
    final textTheme = base.textTheme.copyWith(
      displayLarge: _text(36, 44, FontWeight.w700, colors.textPrimary),
      headlineLarge: _text(28, 36, FontWeight.w700, colors.textPrimary),
      headlineMedium: _text(24, 32, FontWeight.w600, colors.textPrimary),
      headlineSmall: _text(20, 28, FontWeight.w600, colors.textPrimary),
      bodyLarge: _text(16, 24, FontWeight.w400, colors.textPrimary),
      bodyMedium: _text(14, 20, FontWeight.w400, colors.textPrimary),
      bodySmall: _text(12, 16, FontWeight.w400, colors.textSecondary),
      labelLarge: _text(14, 20, FontWeight.w500, colors.textPrimary),
      labelSmall: _text(12, 16, FontWeight.w500, colors.textPrimary),
    );
    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.backgroundPrimary,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
      ),
      // Keep platform-specific component geometry until screen references exist.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.actionPrimary,
          foregroundColor: colors.actionOnPrimary,
          disabledBackgroundColor: colors.actionDisabled,
          minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.actionPrimary,
          minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: textTheme.bodyLarge?.copyWith(color: colors.textSecondary),
        hintStyle: textTheme.bodyLarge?.copyWith(color: colors.textTeritary),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextStyle _text(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color,
  ) {
    return TextStyle(
      fontFamily: AppConstants.fontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color,
    );
  }
}
