import 'package:flutter/widgets.dart';

abstract final class AppConstants {
  static const appName = 'Qalaim';
  static const fontFamily = 'Inter';
  static const defaultLocale = Locale('ru');
  static const supportedLocales = [Locale('ru'), Locale('en'), Locale('kk')];
}

abstract final class AppSpacing {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
  static const s40 = 40.0;
  static const s48 = 48.0;
  static const s64 = 64.0;
}

abstract final class AppRadius {
  static const r0 = 0.0;
  static const r4 = 4.0;
  static const r8 = 8.0;
  static const r12 = 12.0;
  static const r16 = 16.0;
  static const r20 = 20.0;
  static const r24 = 24.0;
  static const full = 999.0;
}

abstract final class AppSizes {
  static const touchTarget = 48.0;
  static const iconSmall = 16.0;
  static const iconMedium = 20.0;
  static const iconLarge = 24.0;
  static const controlSmall = 32.0;
  static const controlMedium = 40.0;
  static const controlLarge = 48.0;
  static const screenPadding = 16.0;
  static const gridGap = 12.0;
}
