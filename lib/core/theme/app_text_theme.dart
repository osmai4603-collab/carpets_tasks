import 'package:flutter/material.dart';
import 'app_font_sizes.dart';
import 'app_fonts.dart';

sealed class AppTextTheme {
  const AppTextTheme._();

  static const TextStyle displayLarge = TextStyle(
    fontFamily: AppFonts.secondary,
    fontSize: AppFontSizes.displayLarge,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: AppFonts.secondary,
    fontSize: AppFontSizes.displayMedium,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: AppFonts.secondary,
    fontSize: AppFontSizes.displaySmall,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: AppFonts.secondary,
    fontSize: AppFontSizes.headlineLarge,
    fontWeight: FontWeight.w700,
    height: 1.25, // 40px / 32px
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: AppFonts.secondary,
    fontSize: AppFontSizes.headlineMedium,
    fontWeight: FontWeight.w600,
    height: 1.33, // 32px / 24px
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: AppFonts.secondary,
    fontSize: AppFontSizes.headlineSmall,
    fontWeight: FontWeight.w600,
    height: 1.4, // 28px / 20px
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.titleLarge,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.titleMedium,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.titleSmall,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyLarge,
    fontWeight: FontWeight.w400,
    height: 1.44, // 26px / 18px
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodyMedium,
    fontWeight: FontWeight.w400,
    height: 1.5, // 24px / 16px
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.bodySmall,
    fontWeight: FontWeight.w400,
    height: 1.42, // 20px / 14px
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.labelLarge,
    fontWeight: FontWeight.w600,
    height: 1.42, // 20px / 14px
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.labelMedium,
    fontWeight: FontWeight.w600,
    height: 1.33, // 16px / 12px
    letterSpacing: 0.5,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.labelSmall,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle numeralData = TextStyle(
    fontFamily: AppFonts.primary,
    fontSize: AppFontSizes.numericDisplay,
    fontWeight: FontWeight.w700,
    height: 1.33, // 24px / 18px
  );

  static const textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
