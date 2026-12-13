import 'package:material_ui/material_ui.dart';

class AppRadius {
  AppRadius._();

  // Radius values from Figma design system (16–24 px scale + pill)
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 9999;

  // Reusable BorderRadius tokens
  static const BorderRadius small = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius iconButton = BorderRadius.all(Radius.circular(14));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius brandMark = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius full = BorderRadius.all(Radius.circular(pill));
}
