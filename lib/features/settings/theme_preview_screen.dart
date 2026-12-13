import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/tipido_brand_mark.dart';
import '../../core/widgets/tipido_card.dart';
import '../../core/widgets/tipido_icon.dart';
import '../../core/widgets/tipido_primary_button.dart';
import '../../core/widgets/tipido_secondary_button.dart';
import '../../core/widgets/tipido_text_field.dart';

class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Design System'),
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm),
          child: Center(
            child: TipidoIconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            _buildBrandHeader(),
            AppSpacing.vXl,
            _buildSectionLabel('COLORS'),
            AppSpacing.vSm,
            _buildColorGrid(),
            AppSpacing.vXl,
            _buildSectionLabel('TYPOGRAPHY'),
            AppSpacing.vSm,
            _buildTypographyCard(),
            AppSpacing.vXl,
            _buildSectionLabel('CARDS (SAMPLE CONTENT)'),
            AppSpacing.vSm,
            _buildCardsShowcase(),
            AppSpacing.vXl,
            _buildSectionLabel('BUTTONS'),
            AppSpacing.vSm,
            _buildButtonsShowcase(),
            AppSpacing.vXl,
            _buildSectionLabel('INPUT FIELDS'),
            AppSpacing.vSm,
            _buildInputsShowcase(),
            AppSpacing.vXl,
            _buildSectionLabel('MINIMAL LINE ICONS'),
            AppSpacing.vSm,
            _buildIconsShowcase(),
            AppSpacing.vXl,
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return const Row(
      children: [
        TipidoBrandMark(size: 48, glyphSize: 26, borderRadius: 14),
        AppSpacing.hMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tipido Design System', style: AppTextStyles.heading2),
              AppSpacing.vXxs,
              Text(
                'Soft neumorphism · Sage & neutral palette',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String title) {
    return Text(title, style: AppTextStyles.eyebrow);
  }

  Widget _buildColorGrid() {
    const swatches = [
      ('Primary', AppColors.accentPrimary),
      ('Pressed', AppColors.accentPressed),
      ('Soft Mint', AppColors.accentSoft),
      ('Canvas', AppColors.bgPrimary),
      ('Elevated', AppColors.bgSurfaceElevated),
      ('Inset', AppColors.bgSurfaceInset),
      ('Success', AppColors.statusSuccess),
      ('Warning', AppColors.statusWarning),
      ('Danger', AppColors.statusDanger),
    ];

    return TipidoCard(
      style: TipidoCardStyle.elevated,
      padding: AppSpacing.cardCompactPadding,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: swatches.map((item) {
          return SizedBox(
            width: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.$2,
                    borderRadius: AppRadius.small,
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                ),
                AppSpacing.vXxs,
                Text(item.$1, style: AppTextStyles.captionMicro),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTypographyCard() {
    return const TipidoCard(
      style: TipidoCardStyle.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('₱1,340.00', style: AppTextStyles.displayLarge),
          AppSpacing.vXs,
          Text('Heading 1 · Smart Budget', style: AppTextStyles.heading1),
          AppSpacing.vXs,
          Text('Heading 2 · Price Comparison', style: AppTextStyles.heading2),
          AppSpacing.vXs,
          Text('Heading 3 · Everyday Essentials', style: AppTextStyles.heading3),
          AppSpacing.vXs,
          Text(
            'Body Regular · Compare sample prices across nearby stores.',
            style: AppTextStyles.bodyRegular,
          ),
          AppSpacing.vXs,
          Text(
            'Body Small · Sample data preview only',
            style: AppTextStyles.bodySmall,
          ),
          AppSpacing.vXs,
          Text('CAPTION MICRO · BEST VALUE', style: AppTextStyles.accentEyebrow),
        ],
      ),
    );
  }

  Widget _buildCardsShowcase() {
    return Column(
      children: [
        TipidoCard(
          style: TipidoCardStyle.raised,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Jasmine Rice (5 kg)',
                      style: AppTextStyles.cardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppSpacing.hXs,
                  Container(
                    padding: AppSpacing.badgePadding,
                    decoration: const BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: AppRadius.full,
                    ),
                    child: const Text(
                      'Sample Deal',
                      style: AppTextStyles.accentEyebrow,
                    ),
                  ),
                ],
              ),
              AppSpacing.vXs,
              const Text(
                'Raised soft neumorphic card · Sample preview item',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        AppSpacing.vMd,
        const TipidoCard(
          style: TipidoCardStyle.accentTint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BUDGET INSIGHT (SAMPLE)', style: AppTextStyles.accentEyebrow),
              AppSpacing.vXs,
              Text(
                'Accent tint surface highlights key savings summaries.',
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
        AppSpacing.vMd,
        const TipidoCard(
          style: TipidoCardStyle.inset,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Inset surface for subtle grouped content.',
                  style: AppTextStyles.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildButtonsShowcase() {
    return Column(
      children: [
        TipidoPrimaryButton(
          label: 'Compare Price',
          leading: const TipidoIcon(
            AppAssets.iconPlus,
            size: TipidoIconSizes.sm,
            color: AppColors.textOnAccent,
          ),
          onPressed: () {},
        ),
        AppSpacing.vSm,
        TipidoSecondaryButton(
          label: 'View Categories',
          leading: const TipidoIcon(
            AppAssets.iconCategories,
            size: TipidoIconSizes.sm,
          ),
          onPressed: () {},
        ),
        AppSpacing.vSm,
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TipidoGhostButton(
                  label: 'See all',
                  onPressed: () {},
                ),
              ),
            ),
            AppSpacing.hSm,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TipidoIconButton(
                  tooltip: 'Menu',
                  icon: const TipidoIcon(AppAssets.iconMenu),
                  onPressed: () {},
                ),
                AppSpacing.hSm,
                TipidoIconButton(
                  tooltip: 'Saved',
                  icon: const TipidoIcon(AppAssets.iconSaved),
                  onPressed: () {},
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInputsShowcase() {
    return const Column(
      children: [
        TipidoTextField(
          hintText: 'Search rice, milk, detergent...',
          prefixIcon: TipidoIcon(
            AppAssets.iconSearch,
            size: TipidoIconSizes.sm,
            color: AppColors.textSecondary,
          ),
        ),
        AppSpacing.vSm,
        TipidoTextField(
          label: 'Monthly Grocery Budget',
          hintText: 'Enter amount (e.g. 12,000)',
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildIconsShowcase() {
    const icons = [
      ('Menu', AppAssets.iconMenu),
      ('Home', AppAssets.iconHome),
      ('Explore', AppAssets.iconExplore),
      ('Categories', AppAssets.iconCategories),
      ('Budget', AppAssets.iconBudget),
      ('AI', AppAssets.iconAiAssistant),
      ('Saved', AppAssets.iconSaved),
      ('Settings', AppAssets.iconSettings),
      ('Search', AppAssets.iconSearch),
      ('Close', AppAssets.iconClose),
      ('Chevron', AppAssets.iconChevronRight),
      ('Plus', AppAssets.iconPlus),
    ];

    return TipidoCard(
      style: TipidoCardStyle.elevated,
      padding: AppSpacing.cardCompactPadding,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.md,
        children: icons.map((item) {
          return SizedBox(
            width: 68,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TipidoIcon(item.$2),
                AppSpacing.vXs,
                Text(
                  item.$1,
                  style: AppTextStyles.captionMicro,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
