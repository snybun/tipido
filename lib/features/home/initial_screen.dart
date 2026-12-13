import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/tipido_brand_mark.dart';

class InitialScreen extends StatelessWidget {
  const InitialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSpacing.vXxl,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const TipidoBrandMark(),
                    AppSpacing.vMd,
                    const Text(
                      AppConstants.appName,
                      style: AppTextStyles.displayLarge,
                      textAlign: TextAlign.center,
                    ),
                    AppSpacing.vMd,
                    Text(
                      AppConstants.splashSubtitle,
                      style: AppTextStyles.bodyRegular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 136,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.bgSurfaceInset,
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusFull,
                          ),
                        ),
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 56,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.accentPrimary,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                        ),
                      ),
                      AppSpacing.vSm,
                      const Text(
                        AppConstants.splashLoadingLabel,
                        style: AppTextStyles.captionMicro,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
