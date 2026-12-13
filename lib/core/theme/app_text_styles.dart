import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppFontWeights {
  AppFontWeights._();

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
}

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle displayLarge = TextStyle(
    fontSize: 32,
    fontWeight: AppFontWeights.bold,
    height: 38 / 32,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: AppFontWeights.semiBold,
    height: 30 / 24,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: AppFontWeights.semiBold,
    height: 26 / 20,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 17,
    fontWeight: AppFontWeights.semiBold,
    height: 22 / 17,
    letterSpacing: -0.1,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyRegular = TextStyle(
    fontSize: 15,
    fontWeight: AppFontWeights.regular,
    height: 22 / 15,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 15,
    fontWeight: AppFontWeights.medium,
    height: 22 / 15,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 13,
    fontWeight: AppFontWeights.regular,
    height: 18 / 13,
    color: AppColors.textSecondary,
  );

  static const TextStyle labelButton = TextStyle(
    fontSize: 15,
    fontWeight: AppFontWeights.semiBold,
    height: 20 / 15,
    letterSpacing: -0.1,
    color: AppColors.textPrimary,
  );

  static const TextStyle captionMicro = TextStyle(
    fontSize: 11,
    fontWeight: AppFontWeights.medium,
    height: 14 / 11,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
  );

  // Semantic heading & label helpers used across Tipido screens
  static const TextStyle screenTitle = heading1;
  static const TextStyle sectionTitle = heading3;
  static const TextStyle cardTitle = heading3;
  static const TextStyle priceDisplay = displayLarge;

  static const TextStyle eyebrow = TextStyle(
    fontSize: 11,
    fontWeight: AppFontWeights.medium,
    height: 14 / 11,
    letterSpacing: 0.6,
    color: AppColors.textSecondary,
  );

  static const TextStyle accentEyebrow = TextStyle(
    fontSize: 11,
    fontWeight: AppFontWeights.semiBold,
    height: 14 / 11,
    letterSpacing: 0.6,
    color: AppColors.textAccent,
  );

  static TextTheme get textTheme => const TextTheme(
        displayLarge: displayLarge,
        displayMedium: heading1,
        headlineLarge: heading1,
        headlineMedium: heading2,
        headlineSmall: heading3,
        titleLarge: heading2,
        titleMedium: heading3,
        titleSmall: bodyMedium,
        bodyLarge: bodyRegular,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelButton,
        labelMedium: bodySmall,
        labelSmall: captionMicro,
      );
}
