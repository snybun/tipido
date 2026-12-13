import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../models/product_category.dart';

class ExploreCategoryCard extends StatelessWidget {
  const ExploreCategoryCard({
    super.key,
    required this.category,
    required this.itemCount,
    this.isSelected = false,
    this.onTap,
  });

  final ProductCategory category;
  final int itemCount;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentSoft : AppColors.bgSurface,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: isSelected
                ? AppColors.accentPrimary
                : AppColors.borderHighlight,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: AppShadows.cardRaised,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.accentPrimary
                        : AppColors.bgSurfaceInset,
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                  ),
                  alignment: Alignment.center,
                  child: TipidoIcon(
                    category.iconAsset,
                    size: TipidoIconSizes.sm,
                    color: isSelected
                        ? AppColors.textOnAccent
                        : AppColors.accentPrimary,
                  ),
                ),
                TipidoIcon(
                  AppAssets.iconChevronRight,
                  size: 16,
                  color: isSelected
                      ? AppColors.accentPrimary
                      : AppColors.textSecondary,
                ),
              ],
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    category.name,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 14,
                      fontWeight: AppFontWeights.semiBold,
                      height: 18 / 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppSpacing.vXxs,
                  Text(
                    '$itemCount items · ${category.tagline}',
                    style: AppTextStyles.captionMicro,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
