import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppShadows {
  AppShadows._();

  // Figma Section 4 — Neumorphic Effect Styles (used selectively on key surfaces)
  static const List<BoxShadow> cardRaised = [
    BoxShadow(
      color: AppColors.shadowDark,
      offset: Offset(6, 6),
      blurRadius: 16,
    ),
    BoxShadow(
      color: AppColors.shadowLight,
      offset: Offset(-6, -6),
      blurRadius: 14,
    ),
  ];

  static const List<BoxShadow> buttonRaised = [
    BoxShadow(
      color: Color(0x99C4C9D6),
      offset: Offset(4, 4),
      blurRadius: 10,
    ),
    BoxShadow(
      color: Color(0xF2FFFFFF),
      offset: Offset(-4, -4),
      blurRadius: 10,
    ),
  ];

  static const List<BoxShadow> buttonAccent = [
    BoxShadow(
      color: AppColors.accentShadowDark,
      offset: Offset(4, 6),
      blurRadius: 14,
    ),
    BoxShadow(
      color: AppColors.accentShadowLight,
      offset: Offset(-3, -3),
      blurRadius: 8,
    ),
  ];

  static const List<BoxShadow> drawerElevation = [
    BoxShadow(
      color: Color(0x1F1F242E),
      offset: Offset(8, 0),
      blurRadius: 28,
    ),
  ];
}
