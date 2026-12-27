import 'package:flutter/material.dart';

final class CategoryColors {
  final Color color50;
  final Color color100;
  final Color color200;
  final Color color300;
  final Color color400;
  final Color color500;
  final Color color600;
  final Color color700;
  final Color color800;
  final Color color900;

  const CategoryColors({
    required this.color50,
    required this.color100,
    required this.color200,
    required this.color300,
    required this.color400,
    required this.color500,
    required this.color600,
    required this.color700,
    required this.color800,
    required this.color900,
  });
}

final class AppColors {
  final CategoryColors brand;
  final CategoryColors success;
  final CategoryColors error;
  final CategoryColors warning;
  final CategoryColors info;
  final CategoryColors neutral;

  const AppColors._({
    required this.brand,
    required this.success,
    required this.error,
    required this.warning,
    required this.info,
    required this.neutral,
  });

  static const light = AppColors._(
    brand: CategoryColors(
      color50: Color(0xFFF0F9F6),
      color100: Color(0xFFD1EBE2),
      color200: Color(0xFFA6D6C6),
      color300: Color(0xFF74BFA8),
      color400: Color(0xFF42A589),
      color500: Color(0xFF1B6B51), // surface-tint
      color600: Color(0xFF065F46), // primary-container / Emerald Green
      color700: Color(0xFF00513B), // on-primary-fixed-variant
      color800: Color(0xFF004532), // primary
      color900: Color(0xFF002116), // on-primary-fixed
    ),
    success: CategoryColors(
      color50: Color(0xFFECFDF5),
      color100: Color(0xFFD1FAE5),
      color200: Color(0xFFA7F3D0),
      color300: Color(0xFF6EE7B7),
      color400: Color(0xFF34D399),
      color500: Color(0xFF10B981), // Green - Completed
      color600: Color(0xFF059669),
      color700: Color(0xFF047857),
      color800: Color(0xFF065F46),
      color900: Color(0xFF064E3B),
    ),
    error: CategoryColors(
      color50: Color(0xFFFEF2F2),
      color100: Color(0xFFFEE2E2),
      color200: Color(0xFFFECACA),
      color300: Color(0xFFFCA5A5),
      color400: Color(0xFFF87171),
      color500: Color(0xFFEF4444), // Red - Urgent
      color600: Color(0xFFDC2626),
      color700: Color(0xFFB91C1C),
      color800: Color(0xFF991B1B),
      color900: Color(0xFF7F1D1D),
    ),
    warning: CategoryColors(
      color50: Color(0xFFFFFBEB),
      color100: Color(0xFFFEF3C7),
      color200: Color(0xFFFDE68A),
      color300: Color(0xFFFCD34D),
      color400: Color(0xFFFBBF24),
      color500: Color(0xFFF59E0B), // Orange/Amber - In-progress
      color600: Color(0xFFD97706), // Secondary / Gold
      color700: Color(0xFFB45309),
      color800: Color(0xFF92400E),
      color900: Color(0xFF78350F),
    ),
    info: CategoryColors(
      color50: Color(0xFFEFF6FF),
      color100: Color(0xFFDBEAFE),
      color200: Color(0xFFBFDBFE),
      color300: Color(0xFF93C5FD),
      color400: Color(0xFF60A5FA),
      color500: Color(0xFF3B82F6), // Blue - Remaining
      color600: Color(0xFF2563EB),
      color700: Color(0xFF1D4ED8),
      color800: Color(0xFF1E40AF),
      color900: Color(0xFF1E3A8A),
    ),
    neutral: CategoryColors(
      color50: Color(0xFFF7FAF6), // surface / background
      color100: Color(0xFFF1F4F0), // surface-container-low
      color200: Color(0xFFECEFEB), // surface-container
      color300: Color(0xFFE6E9E5), // surface-container-high
      color400: Color(0xFFE0E3DF), // surface-container-highest
      color500: Color(0xFFBEC9C2), // outline-variant
      color600: Color(0xFF6F7973), // outline
      color700: Color(0xFF3F4944), // on-surface-variant
      color800: Color(0xFF2D312F), // inverse-surface
      color900: Color(0xFF181C1A), // on-surface
    ),
  );

  static const dark = AppColors._(
    brand: CategoryColors(
      color50: Color(0xFF004D40),
      color100: Color(0xFF00695C),
      color200: Color(0xFF00796B),
      color300: Color(0xFF00897B),
      color400: Color(0xFF009688),
      color500: Color(0xFF26A69A),
      color600: Color(0xFF4DB6AC),
      color700: Color(0xFF80CBC4),
      color800: Color(0xFFB2DFDB),
      color900: Color(0xFFE0F2F1),
    ),
    success: CategoryColors(
      color50: Color(0xFF064E3B),
      color100: Color(0xFF065F46),
      color200: Color(0xFF047857),
      color300: Color(0xFF059669),
      color400: Color(0xFF10B981),
      color500: Color(0xFF34D399),
      color600: Color(0xFF6EE7B7),
      color700: Color(0xFFA7F3D0),
      color800: Color(0xFFD1FAE5),
      color900: Color(0xFFECFDF5),
    ),
    error: CategoryColors(
      color50: Color(0xFF881337),
      color100: Color(0xFF9F1239),
      color200: Color(0xFFBE123C),
      color300: Color(0xFFE11D48),
      color400: Color(0xFFF43F5E),
      color500: Color(0xFFFB7185),
      color600: Color(0xFFFDA4AF),
      color700: Color(0xFFFECDD3),
      color800: Color(0xFFFFE4E6),
      color900: Color(0xFFFFF1F2),
    ),
    warning: CategoryColors(
      color50: Color(0xFF78350F),
      color100: Color(0xFF92400E),
      color200: Color(0xFFB45309),
      color300: Color(0xFFD97706),
      color400: Color(0xFFF59E0B),
      color500: Color(0xFFFBBF24),
      color600: Color(0xFFFCD34D),
      color700: Color(0xFFFDE68A),
      color800: Color(0xFFFEF3C7),
      color900: Color(0xFFFFFBEB),
    ),
    info: CategoryColors(
      color50: Color(0xFF0C4A6E),
      color100: Color(0xFF075985),
      color200: Color(0xFF0369A1),
      color300: Color(0xFF0284C7),
      color400: Color(0xFF0EA5E9),
      color500: Color(0xFF38BDF8),
      color600: Color(0xFF7DD3FC),
      color700: Color(0xFFBAE6FD),
      color800: Color(0xFFE0F2FE),
      color900: Color(0xFFF0F9FF),
    ),
    neutral: CategoryColors(
      color50: Color(0xFF0F172A),
      color100: Color(0xFF1E293B),
      color200: Color(0xFF334155),
      color300: Color(0xFF475569),
      color400: Color(0xFF64748B),
      color500: Color(0xFF94A3B8),
      color600: Color(0xFFCBD5E1),
      color700: Color(0xFFE2E8F0),
      color800: Color(0xFFF1F5F9),
      color900: Color(0xFFF8FAFC),
    ),
  );
}
