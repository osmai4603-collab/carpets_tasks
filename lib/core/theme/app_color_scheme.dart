import 'package:flutter/material.dart';
import 'app_colors.dart';

sealed class AppColorScheme {
  static final light = ColorScheme(
    brightness: Brightness.light,

    // Brand (Primary)
    primary: const Color(0xFF004532),
    onPrimary: const Color(0xFFFFFFFF),
    primaryContainer: const Color(0xFF065F46),
    onPrimaryContainer: const Color(0xFF8BD6B7),
    inversePrimary: const Color(0xFF8BD6B6),

    // Info (Secondary)
    secondary: const Color(0xFF775A1C),
    onSecondary: const Color(0xFFFFFFFF),
    secondaryContainer: const Color(0xFFFDD48A),
    onSecondaryContainer: const Color(0xFF785A1C),

    // Success (Tertiary)
    tertiary: const Color(0xFF323D50),
    onTertiary: const Color(0xFFFFFFFF),
    tertiaryContainer: const Color(0xFF495468),
    onTertiaryContainer: const Color(0xFFBDC8E0),

    // Error
    error: const Color(0xFFBA1A1A),
    onError: const Color(0xFFFFFFFF),
    errorContainer: const Color(0xFFFFDAD6),
    onErrorContainer: const Color(0xFF93000A),

    // Neutral (Surface)
    surface: const Color(0xFFF9FAFB),
    onSurface: const Color(0xFF191C1D),
    surfaceVariant: const Color(0xFFE1E3E4),
    onSurfaceVariant: const Color(0xFF3F4944),

    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: const Color(0xFFF3F4F5),
    surfaceContainer: const Color(0xFFEDEEEF),
    surfaceContainerHigh: const Color(0xFFE7E8E9),
    surfaceContainerHighest: const Color(0xFFE1E3E4),

    surfaceDim: const Color(0xFFD9DADB),
    surfaceBright: const Color(0xFFF8F9FA),

    outline: const Color(0xFF6F7973),
    outlineVariant: const Color(0xFFBEC9C2),
    shadow: const Color(0xFF191C1D).withValues(alpha: 0.1),
    scrim: const Color(0xFF191C1D),
    inverseSurface: const Color(0xFF2E3132),
    onInverseSurface: const Color(0xFFF0F1F2),
    surfaceTint: const Color(0xFF1B6B51),

    // Fixed colors
    primaryFixed: const Color(0xFFA6F2D1),
    primaryFixedDim: const Color(0xFF8BD6B6),
    onPrimaryFixed: const Color(0xFF002116),
    onPrimaryFixedVariant: const Color(0xFF00513B),

    secondaryFixed: const Color(0xFFFFDEA5),
    secondaryFixedDim: const Color(0xFFE8C179),
    onSecondaryFixed: const Color(0xFF261900),
    onSecondaryFixedVariant: const Color(0xFF5D4203),

    tertiaryFixed: const Color(0xFFD8E3FB),
    tertiaryFixedDim: const Color(0xFFBCC7DE),
    onTertiaryFixed: const Color(0xFF111C2D),
    onTertiaryFixedVariant: const Color(0xFF3C475A),
  );

  static final dark = ColorScheme(
    brightness: Brightness.dark,
    
    // Brand (Primary)
    primary: AppColors.dark.brand.color500,
    onPrimary: AppColors.dark.brand.color50,
    primaryContainer: AppColors.dark.brand.color700,
    onPrimaryContainer: AppColors.dark.brand.color100,
    
    // Info (Secondary)
    secondary: AppColors.dark.info.color500,
    onSecondary: AppColors.dark.info.color50,
    secondaryContainer: AppColors.dark.info.color700,
    onSecondaryContainer: AppColors.dark.info.color100,
    
    // Success (Tertiary)
    tertiary: AppColors.dark.success.color500,
    onTertiary: AppColors.dark.success.color50,
    tertiaryContainer: AppColors.dark.success.color700,
    onTertiaryContainer: AppColors.dark.success.color100,
    
    // Error
    error: AppColors.dark.error.color500,
    onError: AppColors.dark.error.color50,
    errorContainer: AppColors.dark.error.color700,
    onErrorContainer: AppColors.dark.error.color100,
    
    // Neutral (Surface)
    surface: AppColors.dark.neutral.color50, // في الوضع الداكن color50 هي الأغمق
    onSurface: AppColors.dark.neutral.color900, // color900 هي الأفتح
    surfaceContainerLowest: AppColors.dark.neutral.color50,
    surfaceContainerLow: AppColors.dark.neutral.color100,
    surfaceContainer: AppColors.dark.neutral.color200,
    surfaceContainerHigh: AppColors.dark.neutral.color300,
    surfaceContainerHighest: AppColors.dark.neutral.color400,
    onSurfaceVariant: AppColors.dark.neutral.color700,
    
    outline: AppColors.dark.neutral.color600,
    outlineVariant: AppColors.dark.neutral.color400,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: AppColors.dark.neutral.color900,
    onInverseSurface: AppColors.dark.neutral.color50,
    inversePrimary: AppColors.dark.brand.color700,
  );

  static ColorScheme of(BuildContext context) => Theme.of(context).colorScheme;
}
