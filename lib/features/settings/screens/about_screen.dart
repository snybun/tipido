import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../widgets/settings_preference_row.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.bgPrimary,
      drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.about),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                HamburgerMenuButton(
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                if (canPop) ...[
                  AppSpacing.hXs,
                  TipidoIconButton(
                    tooltip: 'Back',
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
                const Expanded(
                  child: Text(
                    'About Tipido',
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
            AppSpacing.vMd,
            TipidoCard(
              style: TipidoCardStyle.raised,
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: AppRadius.brandMark,
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      AppAssets.brandGlyph,
                      width: 34,
                      height: 34,
                    ),
                  ),
                  AppSpacing.vSm,
                  const Text(
                    AppConstants.appName,
                    style: AppTextStyles.heading1,
                  ),
                  AppSpacing.vXxs,
                  const Text(
                    AppConstants.appTagline,
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  AppSpacing.vSm,
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.bgSurfaceInset,
                      borderRadius: AppRadius.full,
                    ),
                    child: const Text(
                      'Version 1.0.0',
                      style: AppTextStyles.captionMicro,
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vMd,
            const TipidoCard(
              style: TipidoCardStyle.raised,
              padding: AppSpacing.cardCompactPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('WHAT TIPIDO HELPS YOU DO', style: AppTextStyles.eyebrow),
                  AppSpacing.vSm,
                  _FeatureBullet(
                    title: 'Smart Price Comparison',
                    subtitle:
                        'Compare identical product sizes and variants across stores to spot the lowest price and potential savings.',
                  ),
                  AppSpacing.vSm,
                  _FeatureBullet(
                    title: 'Budget Assistant',
                    subtitle:
                        'Set separate daily, weekly, and monthly limits with live progress tracking and reminders.',
                  ),
                  AppSpacing.vSm,
                  _FeatureBullet(
                    title: 'Shopping List & Expense Tracker',
                    subtitle:
                        'Plan upcoming purchases against your remaining budget and log real expenses without double-counting.',
                  ),
                ],
              ),
            ),
            AppSpacing.vMd,
            TipidoCard(
              style: TipidoCardStyle.raised,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Column(
                children: [
                  SettingsPreferenceRow.chevron(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy & Data Protection',
                    subtitle: 'Learn how Tipido handles your account data',
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.privacy);
                    },
                  ),
                  const Divider(height: 1),
                  SettingsPreferenceRow.chevron(
                    icon: Icons.palette_outlined,
                    title: 'Design System Preview',
                    subtitle: 'Inspect Tipido UI components and tokens',
                    onTap: () {
                      Navigator.of(context).pushNamed(AppRoutes.themePreview);
                    },
                  ),
                ],
              ),
            ),
            AppSpacing.vMd,
            const Text(
              'Sample store listings and preview prices are clearly labeled until live database feeds are connected.',
              style: AppTextStyles.captionMicro,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureBullet extends StatelessWidget {
  const _FeatureBullet({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Icons.check_circle_outline_rounded,
            size: 16,
            color: AppColors.textAccent,
          ),
        ),
        AppSpacing.hXs,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyMedium),
              AppSpacing.vXxs,
              Text(subtitle, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
