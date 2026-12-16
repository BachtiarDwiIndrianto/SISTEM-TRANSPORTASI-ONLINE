import 'package:flutter/material.dart';

class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double input = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double sheet = 24;
  static const double pill = 9999;

  static const BorderRadius cardBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius inputBorder = BorderRadius.all(
    Radius.circular(input),
  );
  static const BorderRadius sheetBorder = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius dialogBorder = BorderRadius.all(
    Radius.circular(sheet),
  );
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
}
