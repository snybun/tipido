import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/tipido_brand_mark.dart';
import '../../core/widgets/tipido_primary_button.dart';
import '../../core/widgets/tipido_secondary_button.dart';

class InitialScreen extends StatelessWidget {
  const InitialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth,
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: AppSpacing.xl,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AppSpacing.vXl,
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
                        padding: const EdgeInsets.only(
                          top: AppSpacing.xl,
                          bottom: AppSpacing.lg,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 136,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.bgSurfaceInset,
                                borderRadius: AppRadius.full,
                              ),
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: 56,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.accentPrimary,
                                  borderRadius: AppRadius.full,
                                ),
                              ),
                            ),
                            AppSpacing.vSm,
                            const Text(
                              AppConstants.splashLoadingLabel,
                              style: AppTextStyles.captionMicro,
                              textAlign: TextAlign.center,
                            ),
                            AppSpacing.vLg,
                            TipidoPrimaryButton(
                              label: 'Log In',
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.login);
                              },
                            ),
                            AppSpacing.vSm,
                            TipidoSecondaryButton(
                              label: 'Explore Dashboard',
                              onPressed: () {
                                Navigator.of(context).pushNamed(AppRoutes.home);
                              },
                            ),
                            AppSpacing.vXs,
                            TipidoGhostButton(
                              label: 'Preview Design System',
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.themePreview,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
