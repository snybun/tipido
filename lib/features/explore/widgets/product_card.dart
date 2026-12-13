import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_products_data.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.categoryLabel,
    this.onTap,
    this.onAddToList,
    this.inListQuantity = 0,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final Product product;
  final String? categoryLabel;
  final VoidCallback? onTap;
  final VoidCallback? onAddToList;
  final int inListQuantity;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final lowestOffer = product.lowestOffer;
    final savings = product.potentialSavings;

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadius.button,
            child: SvgPicture.asset(
              product.imageAsset,
              width: 64,
              height: 64,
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
                          if (categoryLabel != null)
                            Text(
                              categoryLabel!.toUpperCase(),
                              style: AppTextStyles.captionMicro,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          Text(
                            product.name,
                            style: AppTextStyles.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${product.brand} · ${product.unit}',
                            style: AppTextStyles.captionMicro,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.hXs,
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            SampleProductsData.formatPeso(product.lowestPrice),
                            style: AppTextStyles.labelButton,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (savings > 0) ...[
                            AppSpacing.vXxs,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 3,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.accentSoft,
                                borderRadius: AppRadius.full,
                              ),
                              child: Text(
                                'Save ${SampleProductsData.formatPeso(savings)}',
                                style: AppTextStyles.captionMicro.copyWith(
                                  color: AppColors.textAccent,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                AppSpacing.vXs,
                Text(
                  product.description,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXs,
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        'From ${lowestOffer.storeName} · ${product.offers.length} sample stores',
                        style: AppTextStyles.captionMicro,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onToggleFavorite != null) ...[
                      AppSpacing.hXs,
                      IconButton(
                        tooltip: isFavorite
                            ? 'Remove ${product.name} from favorites'
                            : 'Save ${product.name} to favorites',
                        onPressed: onToggleFavorite,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        icon: Icon(
                          isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 19,
                          color: isFavorite
                              ? AppColors.accentPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (onAddToList != null) ...[
                      AppSpacing.hXs,
                      Flexible(
                        child: GestureDetector(
                          onTap: onAddToList,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: inListQuantity > 0
                                  ? AppColors.accentSoft
                                  : AppColors.bgSurfaceInset,
                              borderRadius: AppRadius.full,
                              border: Border.all(
                                color: inListQuantity > 0
                                    ? AppColors.accentPrimary
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: Text(
                              inListQuantity > 0
                                  ? 'In List ($inListQuantity)'
                                  : '+ List',
                              style: AppTextStyles.captionMicro.copyWith(
                                color: inListQuantity > 0
                                    ? AppColors.textAccent
                                    : AppColors.textPrimary,
                                fontWeight: AppFontWeights.semiBold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ],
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
