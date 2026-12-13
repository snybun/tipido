import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'hamburger_menu_button.dart';
import 'tipido_brand_mark.dart';
import 'tipido_card.dart';
import 'tipido_navigation_drawer.dart';
import 'tipido_secondary_button.dart';

class FeaturePlaceholderScreen extends StatefulWidget {
  const FeaturePlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.route,
    this.showThemePreviewAction = false,
    this.showBrandHeader = false,
  });

  final String title;
  final String subtitle;
  final String route;
  final bool showThemePreviewAction;
  final bool showBrandHeader;

  @override
  State<FeaturePlaceholderScreen> createState() =>
      _FeaturePlaceholderScreenState();
}

class _FeaturePlaceholderScreenState extends State<FeaturePlaceholderScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: TipidoNavigationDrawer(currentRoute: widget.route),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  HamburgerMenuButton(
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Text(
                      widget.title,
                      style: AppTextStyles.heading2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              AppSpacing.vXl,
              TipidoCard(
                style: TipidoCardStyle.raised,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.showBrandHeader) ...[
                      const Row(
                        children: [
                          TipidoBrandMark(
                            size: 44,
                            glyphSize: 24,
                            borderRadius: 12,
                          ),
                          AppSpacing.hSm,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppConstants.appName,
                                  style: AppTextStyles.heading3,
                                ),
                                Text(
                                  AppConstants.appTagline,
                                  style: AppTextStyles.captionMicro,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vMd,
                    ],
                    Text(widget.title, style: AppTextStyles.heading3),
                    AppSpacing.vXs,
                    Text(
                      widget.subtitle,
                      style: AppTextStyles.bodyRegular.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (widget.showThemePreviewAction) ...[
                      AppSpacing.vMd,
                      TipidoSecondaryButton(
                        label: 'Preview Design System',
                        onPressed: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.themePreview,
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.vMd,
              Align(
                alignment: Alignment.centerLeft,
                child: TipidoGhostButton(
                  label: 'Back to Home',
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (_) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
