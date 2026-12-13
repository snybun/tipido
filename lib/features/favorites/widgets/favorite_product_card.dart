import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../compare/data/sample_comparison_data.dart';
import '../models/favorite_product.dart';

class FavoriteProductCard extends StatelessWidget {
  const FavoriteProductCard({
    super.key,
    required this.item,
    required this.onOpenDetails,
    required this.onCompare,
    required this.onRemove,
  });

  final FavoriteProduct item;
  final VoidCallback onOpenDetails;
  final VoidCallback onCompare;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final priceLabel = item.hasValidPrice
        ? SampleComparisonData.formatPeso(item.lowestSamplePrice!)
        : 'Price unavailable';

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onOpenDetails,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.button,
            child: SvgPicture.asset(
              item.imageAsset,
              width: 56,
              height: 56,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.categoryLabel.toUpperCase(),
                            style: AppTextStyles.captionMicro,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            item.name,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: AppFontWeights.semiBold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${item.brand} · ${item.unit}',
                            style: AppTextStyles.captionMicro,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${item.name} from favorites',
                      onPressed: onRemove,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      icon: const Icon(
                        Icons.bookmark_remove_outlined,
                        size: 19,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vXs,
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            priceLabel,
                            style: item.hasValidPrice
                                ? AppTextStyles.labelButton
                                : AppTextStyles.captionMicro,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (item.storeName != null)
                            Text(
                              'Lowest sample · ${item.storeName}'
                              '${item.potentialSavings > 0 ? ' · Save ${SampleComparisonData.formatPeso(item.potentialSavings)}' : ''}',
                              style: AppTextStyles.captionMicro,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    AppSpacing.hXs,
                    GestureDetector(
                      onTap: onCompare,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: AppRadius.full,
                          border: Border.all(color: AppColors.accentPrimary),
                        ),
                        child: Text(
                          'Compare',
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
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
