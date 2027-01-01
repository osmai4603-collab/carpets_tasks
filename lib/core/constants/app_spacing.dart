import 'package:flutter/material.dart';

sealed class Spacing {
  const Spacing._();

  static const double xsmall = 4.0;
  static const double small = 8.0;
  static const double medium = 16.0;
  static const double large = 24.0;
  static const double xlarge = 32.0;

  static const double base = 8.0;
  static const double containerMargin = 20.0; // margin-mobile
  static const double gutter = 12.0; // gutter-mobile
  static const double touchTargetMin = 48.0;
  static const double inputFieldMinHeight = touchTargetMin;
  static const EdgeInsets inputFieldContentPadding = EdgeInsets.symmetric(
    horizontal: 14,
    vertical: 12,
  );

  static const double stackSm = 8.0;
  static const double stackMd = 16.0;
  static const double stackLg = 24.0;

  // EdgeInsets
  static const EdgeInsets paddingAllXs = EdgeInsets.all(xsmall);
  static const EdgeInsets smallPadding = EdgeInsets.all(small);
  static const EdgeInsets mediumPadding = EdgeInsets.all(medium);
  static const EdgeInsets largePadding = EdgeInsets.all(large);
  static const EdgeInsets paddingAllXl = EdgeInsets.all(xlarge);

  static const EdgeInsets xsmallPaddingHorizontal = EdgeInsets.symmetric(
    horizontal: xsmall,
  );
  static const EdgeInsets smallPaddingHorizontal = EdgeInsets.symmetric(
    horizontal: small,
  );
  static const EdgeInsets mediumPaddingHorizontal = EdgeInsets.symmetric(
    horizontal: medium,
  );
  static const EdgeInsets largePaddingHorizontal = EdgeInsets.symmetric(
    horizontal: large,
  );

  static const EdgeInsets xsmallPaddingVertical = EdgeInsets.symmetric(
    vertical: xsmall,
  );
  static const EdgeInsets smallPaddingVertical = EdgeInsets.symmetric(
    vertical: small,
  );
  static const EdgeInsets mediumPaddingVertical = EdgeInsets.symmetric(
    vertical: medium,
  );
  static const EdgeInsets largePaddingVertical = EdgeInsets.symmetric(
    vertical: large,
  );

  // Aliases for common combinations
  static const EdgeInsets paddingHVMedium = EdgeInsets.symmetric(
    horizontal: medium,
    vertical: small,
  );
  static const EdgeInsets paddingHVSmall = EdgeInsets.symmetric(
    horizontal: small,
    vertical: xsmall,
  );

  // Spacing Widgets
  static const Widget verticalSpaceTiny = SizedBox(height: xsmall);
  static const Widget verticalSpaceSmall = SizedBox(height: small);
  static const Widget verticalSpaceMedium = SizedBox(height: medium);
  static const Widget verticalSpaceLarge = SizedBox(height: large);
  static const Widget verticalSpaceXLarge = SizedBox(height: xlarge);

  static const Widget horizontalSpaceTiny = SizedBox(width: xsmall);
  static const Widget horizontalSpaceSmall = SizedBox(width: small);
  static const Widget horizontalSpaceMedium = SizedBox(width: medium);
  static const Widget horizontalSpaceLarge = SizedBox(width: large);
  static const Widget horizontalSpaceXLarge = SizedBox(width: xlarge);
  static const Widget verticalSpaceXXLarge = SizedBox(height: 48.0);
}
