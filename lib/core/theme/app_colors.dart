import 'package:flutter/material.dart';

/// Primitive names preserve the source Figma spelling (Netural).
abstract final class AppColorPrimitives {
  static const netural0 = Color(0xFFFFFFFF);
  static const netural50 = Color(0xFFFAFAFA);
  static const netural100 = Color(0xFFF5F5F5);
  static const netural200 = Color(0xFFE5E5E5);
  static const netural300 = Color(0xFFD4D4D4);
  static const netural400 = Color(0xFFA3A3A3);
  static const netural500 = Color(0xFF737373);
  static const netural600 = Color(0xFF525252);
  static const netural700 = Color(0xFF404040);
  static const netural800 = Color(0xFF262626);
  static const netural850 = Color(0xFF1C1C1C);
  static const netural900 = Color(0xFF171717);
  static const netural925 = Color(0xFF121212);
  static const netural950 = Color(0xFF0A0A0A);
  static const netural1000 = Color(0xFF000000);
  static const green100 = Color(0xFFDCFCE7);
  static const green300 = Color(0xFF86EFAC);
  static const green700 = Color(0xFF15803D);
  static const green950 = Color(0xFF052E16);
  static const red100 = Color(0xFFFEE2E2);
  static const red300 = Color(0xFFFCA5A5);
  static const red600 = Color(0xFFDC2626);
  static const red950 = Color(0xFF450A0A);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber300 = Color(0xFFFCD34D);
  static const amber700 = Color(0xFFB45309);
  static const amber950 = Color(0xFF451A03);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue300 = Color(0xFF93C5FD);
  static const blue600 = Color(0xFF2563EB);
  static const blue950 = Color(0xFF172554);
}

/// Semantic colors available through `Theme.of(context).extension<AppColors>()`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.backgroundPrimary,
    required this.backgroundSecondary,
    required this.surfacePrimary,
    required this.surfaceSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTeritary,
    required this.textInverse,
    required this.borderDefault,
    required this.borderStrong,
    required this.actionPrimary,
    required this.actionOnPrimary,
    required this.actionSecondary,
    required this.actionDisabled,
    required this.statusSuccess,
    required this.statusSuccessSurface,
    required this.statusError,
    required this.statusErrorSurface,
    required this.statusWarning,
    required this.statusWarningSurface,
    required this.statusInfo,
    required this.commercePriceDecrease,
    required this.commercePriceIncrease,
    required this.commerceDiscount,
    required this.commerceOutOfStock,
  });

  static const light = AppColors(
    backgroundPrimary: AppColorPrimitives.netural50,
    backgroundSecondary: AppColorPrimitives.netural100,
    surfacePrimary: AppColorPrimitives.netural0,
    surfaceSecondary: AppColorPrimitives.netural100,
    textPrimary: AppColorPrimitives.netural900,
    textSecondary: AppColorPrimitives.netural600,
    textTeritary: AppColorPrimitives.netural500,
    textInverse: AppColorPrimitives.netural0,
    borderDefault: AppColorPrimitives.netural200,
    borderStrong: AppColorPrimitives.netural500,
    actionPrimary: AppColorPrimitives.netural900,
    actionOnPrimary: AppColorPrimitives.netural0,
    actionSecondary: AppColorPrimitives.netural100,
    actionDisabled: AppColorPrimitives.netural200,
    statusSuccess: AppColorPrimitives.green700,
    statusSuccessSurface: AppColorPrimitives.green100,
    statusError: AppColorPrimitives.red600,
    statusErrorSurface: AppColorPrimitives.red100,
    statusWarning: AppColorPrimitives.amber700,
    statusWarningSurface: AppColorPrimitives.amber100,
    statusInfo: AppColorPrimitives.blue600,
    commercePriceDecrease: AppColorPrimitives.green700,
    commercePriceIncrease: AppColorPrimitives.red600,
    commerceDiscount: AppColorPrimitives.netural900,
    commerceOutOfStock: AppColorPrimitives.netural600,
  );

  static const dark = AppColors(
    backgroundPrimary: AppColorPrimitives.netural950,
    backgroundSecondary: AppColorPrimitives.netural925,
    surfacePrimary: AppColorPrimitives.netural900,
    surfaceSecondary: AppColorPrimitives.netural800,
    textPrimary: AppColorPrimitives.netural50,
    textSecondary: AppColorPrimitives.netural300,
    textTeritary: AppColorPrimitives.netural400,
    textInverse: AppColorPrimitives.netural900,
    borderDefault: AppColorPrimitives.netural700,
    borderStrong: AppColorPrimitives.netural500,
    actionPrimary: AppColorPrimitives.netural100,
    actionOnPrimary: AppColorPrimitives.netural900,
    actionSecondary: AppColorPrimitives.netural800,
    actionDisabled: AppColorPrimitives.netural800,
    statusSuccess: AppColorPrimitives.green300,
    statusSuccessSurface: AppColorPrimitives.green950,
    statusError: AppColorPrimitives.red300,
    statusErrorSurface: AppColorPrimitives.red950,
    statusWarning: AppColorPrimitives.amber300,
    statusWarningSurface: AppColorPrimitives.amber950,
    statusInfo: AppColorPrimitives.blue300,
    commercePriceDecrease: AppColorPrimitives.green300,
    commercePriceIncrease: AppColorPrimitives.red300,
    commerceDiscount: AppColorPrimitives.netural100,
    commerceOutOfStock: AppColorPrimitives.netural400,
  );

  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color surfacePrimary;
  final Color surfaceSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTeritary;
  final Color textInverse;
  final Color borderDefault;
  final Color borderStrong;
  final Color actionPrimary;
  final Color actionOnPrimary;
  final Color actionSecondary;
  final Color actionDisabled;
  final Color statusSuccess;
  final Color statusSuccessSurface;
  final Color statusError;
  final Color statusErrorSurface;
  final Color statusWarning;
  final Color statusWarningSurface;
  final Color statusInfo;
  final Color commercePriceDecrease;
  final Color commercePriceIncrease;
  final Color commerceDiscount;
  final Color commerceOutOfStock;

  @override
  AppColors copyWith({
    Color? backgroundPrimary,
    Color? backgroundSecondary,
    Color? surfacePrimary,
    Color? surfaceSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTeritary,
    Color? textInverse,
    Color? borderDefault,
    Color? borderStrong,
    Color? actionPrimary,
    Color? actionOnPrimary,
    Color? actionSecondary,
    Color? actionDisabled,
    Color? statusSuccess,
    Color? statusSuccessSurface,
    Color? statusError,
    Color? statusErrorSurface,
    Color? statusWarning,
    Color? statusWarningSurface,
    Color? statusInfo,
    Color? commercePriceDecrease,
    Color? commercePriceIncrease,
    Color? commerceDiscount,
    Color? commerceOutOfStock,
  }) => AppColors(
    backgroundPrimary: backgroundPrimary ?? this.backgroundPrimary,
    backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
    surfacePrimary: surfacePrimary ?? this.surfacePrimary,
    surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textTeritary: textTeritary ?? this.textTeritary,
    textInverse: textInverse ?? this.textInverse,
    borderDefault: borderDefault ?? this.borderDefault,
    borderStrong: borderStrong ?? this.borderStrong,
    actionPrimary: actionPrimary ?? this.actionPrimary,
    actionOnPrimary: actionOnPrimary ?? this.actionOnPrimary,
    actionSecondary: actionSecondary ?? this.actionSecondary,
    actionDisabled: actionDisabled ?? this.actionDisabled,
    statusSuccess: statusSuccess ?? this.statusSuccess,
    statusSuccessSurface: statusSuccessSurface ?? this.statusSuccessSurface,
    statusError: statusError ?? this.statusError,
    statusErrorSurface: statusErrorSurface ?? this.statusErrorSurface,
    statusWarning: statusWarning ?? this.statusWarning,
    statusWarningSurface: statusWarningSurface ?? this.statusWarningSurface,
    statusInfo: statusInfo ?? this.statusInfo,
    commercePriceDecrease: commercePriceDecrease ?? this.commercePriceDecrease,
    commercePriceIncrease: commercePriceIncrease ?? this.commercePriceIncrease,
    commerceDiscount: commerceDiscount ?? this.commerceDiscount,
    commerceOutOfStock: commerceOutOfStock ?? this.commerceOutOfStock,
  );

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      backgroundPrimary: Color.lerp(
        backgroundPrimary,
        other.backgroundPrimary,
        t,
      )!,
      backgroundSecondary: Color.lerp(
        backgroundSecondary,
        other.backgroundSecondary,
        t,
      )!,
      surfacePrimary: Color.lerp(surfacePrimary, other.surfacePrimary, t)!,
      surfaceSecondary: Color.lerp(
        surfaceSecondary,
        other.surfaceSecondary,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTeritary: Color.lerp(textTeritary, other.textTeritary, t)!,
      textInverse: Color.lerp(textInverse, other.textInverse, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      actionOnPrimary: Color.lerp(actionOnPrimary, other.actionOnPrimary, t)!,
      actionSecondary: Color.lerp(actionSecondary, other.actionSecondary, t)!,
      actionDisabled: Color.lerp(actionDisabled, other.actionDisabled, t)!,
      statusSuccess: Color.lerp(statusSuccess, other.statusSuccess, t)!,
      statusSuccessSurface: Color.lerp(
        statusSuccessSurface,
        other.statusSuccessSurface,
        t,
      )!,
      statusError: Color.lerp(statusError, other.statusError, t)!,
      statusErrorSurface: Color.lerp(
        statusErrorSurface,
        other.statusErrorSurface,
        t,
      )!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      statusWarningSurface: Color.lerp(
        statusWarningSurface,
        other.statusWarningSurface,
        t,
      )!,
      statusInfo: Color.lerp(statusInfo, other.statusInfo, t)!,
      commercePriceDecrease: Color.lerp(
        commercePriceDecrease,
        other.commercePriceDecrease,
        t,
      )!,
      commercePriceIncrease: Color.lerp(
        commercePriceIncrease,
        other.commercePriceIncrease,
        t,
      )!,
      commerceDiscount: Color.lerp(
        commerceDiscount,
        other.commerceDiscount,
        t,
      )!,
      commerceOutOfStock: Color.lerp(
        commerceOutOfStock,
        other.commerceOutOfStock,
        t,
      )!,
    );
  }
}
