import 'package:flutter/material.dart';

sealed class AppRadius {
  const AppRadius._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 9999.0;

  static const Radius radiusXs = Radius.circular(xs);
  static const Radius radiusSm = Radius.circular(sm);
  static const Radius radiusMd = Radius.circular(md);
  static const Radius radiusLg = Radius.circular(lg);
  static const Radius radiusXl = Radius.circular(xl);
  static const Radius radiusFull = Radius.circular(full);

  static final BorderRadius xsmallBorderRadius = BorderRadius.circular(xs);
  static final BorderRadius smllBorderRadius = BorderRadius.circular(sm);
  static final BorderRadius smallBorderRadius = smllBorderRadius;
  static final BorderRadius mediumBorderRadius = BorderRadius.circular(md);
  static final BorderRadius largeBorderRadius = BorderRadius.circular(lg);
  static final BorderRadius xlargeBorderRadius = BorderRadius.circular(xl);
  static final BorderRadius borderRadiusFull = BorderRadius.circular(full);

  // Aliases to match existing usage
  static final BorderRadius borderRadiusSmall = smllBorderRadius;
  static final BorderRadius borderRadiusMedium = mediumBorderRadius;
  static final BorderRadius borderRadiusLarge = largeBorderRadius;

  static const double extraSmall = xs;
  static const double small = sm;
  static const double medium = md;
  static const double large = lg;
  static const double extraLarge = xl;
}
