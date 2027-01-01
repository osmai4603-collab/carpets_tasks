import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
final class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color success;
  final Color warning;
  final Color info;

  static final light = AppSemanticColors(
    success: AppColors.light.success.color700,
    warning: AppColors.light.warning.color700,
    info: AppColors.light.info.color700,
  );

  static final dark = AppSemanticColors(
    success: AppColors.dark.success.color600,
    warning: AppColors.dark.warning.color600,
    info: AppColors.dark.info.color600,
  );

  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? info}) {
    return AppSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant AppSemanticColors? other,
    double t,
  ) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}