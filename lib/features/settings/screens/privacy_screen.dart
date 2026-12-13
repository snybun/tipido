import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_secondary_button.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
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
                TipidoIconButton(
                  tooltip: 'Back',
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Expanded(
                  child: Text(
                    'Privacy & Data',
                    style: AppTextStyles.heading3,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
            AppSpacing.vMd,
            const TipidoCard(
              style: TipidoCardStyle.accentTint,
              padding: AppSpacing.cardCompactPadding,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 22,
                    color: AppColors.textAccent,
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Private by Design',
                          style: AppTextStyles.heading3,
                        ),
                        AppSpacing.vXxs,
                        Text(
                          'Your personal budgets, expenses, shopping lists, and profile details stay private to your Tipido account.',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.vMd,
            const _PrivacySectionCard(
              icon: Icons.person_pin_outlined,
              title: 'Account Isolation',
              description:
                  'User profile data, budgets, and expense records are scoped exclusively to your signed-in account ID and are cleared from active memory on sign-out so other accounts cannot view your private information.',
            ),
            AppSpacing.vSm,
            const _PrivacySectionCard(
              icon: Icons.lock_outline_rounded,
              title: 'Password Security',
              description:
                  'Passwords are managed through Firebase Authentication only. Tipido never saves raw passwords in Cloud Firestore or local preferences.',
            ),
            AppSpacing.vSm,
            const _PrivacySectionCard(
              icon: Icons.cloud_outlined,
              title: 'Profile Photos & Cloud Storage',
              description:
                  'When Firebase Storage is connected, profile pictures are uploaded to your private user path (users/<uid>/profile/) with strict per-user access control.',
            ),
            AppSpacing.vSm,
            const _PrivacySectionCard(
              icon: Icons.price_check_outlined,
              title: 'Transparent Pricing Data',
              description:
                  'Tipido clearly labels sample store listings and estimated totals. Sample prices are never represented as real-time store prices.',
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySectionCard extends StatelessWidget {
  const _PrivacySectionCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.bgSurfaceInset,
              borderRadius: AppRadius.small,
            ),
            child: Icon(icon, size: 18, color: AppColors.textAccent),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium),
                AppSpacing.vXxs,
                Text(description, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
