/// Design Tokens - Borders
/// Sistema de bordes y radios consistente
library;

import 'package:flutter/material.dart';
import 'colors.dart';

class DesignBorders {
  // Border radius
  static const double radiusNone = 0;
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusXLarge = 16.0;
  static const double radiusCircular = 9999.0; // Para botones pill

  // Border width
  static const double widthNone = 0;
  static const double widthThin = 1.0;
  static const double widthMedium = 2.0;
  static const double widthThick = 3.0;

  // BorderRadius presets
  static const BorderRadius roundedNone = BorderRadius.zero;

  static const BorderRadius roundedSmall = BorderRadius.all(
    Radius.circular(radiusSmall),
  );

  static const BorderRadius roundedMedium = BorderRadius.all(
    Radius.circular(radiusMedium),
  );

  static const BorderRadius roundedLarge = BorderRadius.all(
    Radius.circular(radiusLarge),
  );

  static const BorderRadius roundedXLarge = BorderRadius.all(
    Radius.circular(radiusXLarge),
  );

  static const BorderRadius roundedCircular = BorderRadius.all(
    Radius.circular(radiusCircular),
  );

  // Border presets
  static const Border borderNone = Border();

  static const Border borderThin = Border.fromBorderSide(
    BorderSide(
      color: DesignColors.outline,
      width: widthThin,
    ),
  );

  static const Border borderMedium = Border.fromBorderSide(
    BorderSide(
      color: DesignColors.outline,
      width: widthMedium,
    ),
  );

  static const Border borderThick = Border.fromBorderSide(
    BorderSide(
      color: DesignColors.outline,
      width: widthThick,
    ),
  );

  // Input borders
  static const Border inputBorder = Border.fromBorderSide(
    BorderSide(
      color: DesignColors.inputBorder,
      width: widthThin,
    ),
  );

  static const Border inputBorderFocus = Border.fromBorderSide(
    BorderSide(
      color: DesignColors.inputBorderFocus,
      width: widthMedium,
    ),
  );

  static const Border inputBorderError = Border.fromBorderSide(
    BorderSide(
      color: DesignColors.inputBorderError,
      width: widthMedium,
    ),
  );

  // RoundedRectangleBorder presets para Material widgets
  static const RoundedRectangleBorder shapeSmall = RoundedRectangleBorder(
    borderRadius: roundedSmall,
  );

  static const RoundedRectangleBorder shapeMedium = RoundedRectangleBorder(
    borderRadius: roundedMedium,
  );

  static const RoundedRectangleBorder shapeLarge = RoundedRectangleBorder(
    borderRadius: roundedLarge,
  );

  static const RoundedRectangleBorder shapeCircular = RoundedRectangleBorder(
    borderRadius: roundedCircular,
  );

  // Specific component shapes
  static const RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
    borderRadius: roundedMedium,
  );

  static const RoundedRectangleBorder inputShape = RoundedRectangleBorder(
    borderRadius: roundedMedium,
  );

  static const RoundedRectangleBorder cardShape = RoundedRectangleBorder(
    borderRadius: roundedMedium,
  );

  static const RoundedRectangleBorder modalShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(radiusLarge),
      topRight: Radius.circular(radiusLarge),
    ),
  );
}