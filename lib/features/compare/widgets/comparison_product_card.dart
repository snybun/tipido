import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../data/sample_comparison_data.dart';
import '../models/comparison_models.dart';

class ComparisonProductCard extends StatelessWidget {
  const ComparisonProductCard({
    super.key,
    required this.product,
    required this.isSaved,
    required this.onToggleSave,
    this.lowestPrice,
    this.highestPrice,
    this.potentialSavings,
  });

  final ComparableProduct product;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final double? lowestPrice;
  final double? highestPrice;
  final double? potentialSavings;

  String get _priceRangeLabel {
    if (lowestPrice == null || highestPrice == null) {
      return 'No sample price range available';
    }
    if (lowestPrice == highestPrice) {
      return 'Sample price ${SampleComparisonData.formatPeso(lowestPrice!)}';
    }
    return 'Sample range ${SampleComparisonData.formatPeso(lowestPrice!)} – '
        '${SampleComparisonData.formatPeso(highestPrice!)}';
  }

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.button,
            child: SvgPicture.asset(
              product.imageAsset,
              width: 72,
              height: 72,
            ),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.categoryLabel.toUpperCase(),
                  style: AppTextStyles.accentEyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  product.name,
                  style: AppTextStyles.heading3,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  '${product.brand} · ${product.spec.displayLabel}',
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  _priceRangeLabel,
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXs,
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: onToggleSave,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isSaved
                              ? AppColors.accentPrimary
                              : AppColors.bgSurfaceElevated,
                          borderRadius: AppRadius.full,
                          border: Border.all(
                            color: isSaved
                                ? AppColors.accentPrimary
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TipidoIcon(
                              AppAssets.iconSaved,
                              size: 14,
                              color: isSaved
                                  ? AppColors.textOnAccent
                                  : AppColors.textPrimary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isSaved ? 'Saved' : 'Save Product',
                                style: AppTextStyles.captionMicro.copyWith(
                                  color: isSaved
                                      ? AppColors.textOnAccent
                                      : AppColors.textPrimary,
                                  fontWeight: AppFontWeights.semiBold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (potentialSavings != null && potentialSavings! > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 5,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: AppRadius.full,
                        ),
                        child: Text(
                          'Save up to ${SampleComparisonData.formatPeso(potentialSavings!)}',
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
