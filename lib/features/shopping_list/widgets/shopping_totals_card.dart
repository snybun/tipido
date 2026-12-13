import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_shopping_list_data.dart';
import '../models/shopping_list_models.dart';

class ShoppingTotalsCard extends StatelessWidget {
  const ShoppingTotalsCard({
    super.key,
    required this.totals,
  });

  final ShoppingListTotals totals;

  @override
  Widget build(BuildContext context) {
    final progressRatio = totals.itemCount == 0
        ? 0.0
        : (totals.purchasedCount / totals.itemCount).clamp(0.0, 1.0);

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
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
                    const Text(
                      'ESTIMATED LIST TOTAL',
                      style: AppTextStyles.eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      SampleShoppingListData.formatPeso(
                        totals.estimatedTotalCost,
                      ),
                      style: AppTextStyles.priceDisplay.copyWith(fontSize: 28),
                    ),
                  ],
                ),
              ),
              AppSpacing.hXs,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 4,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: AppRadius.full,
                ),
                child: Text(
                  '${totals.purchasedCount}/${totals.itemCount} purchased',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textAccent,
                    fontWeight: AppFontWeights.semiBold,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          ClipRRect(
            borderRadius: AppRadius.full,
            child: Container(
              height: 6,
              width: double.infinity,
              color: AppColors.bgSurfaceInset,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 200),
                widthFactor: progressRatio,
                child: Container(
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.accentPrimary,
                    borderRadius: AppRadius.full,
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.vSm,
          const Divider(height: 1),
          AppSpacing.vSm,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'To Buy (${totals.unpurchasedUnits} units)',
                      style: AppTextStyles.captionMicro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      'Est. ${SampleShoppingListData.formatPeso(totals.estimatedUnpurchasedCost)}',
                      style: AppTextStyles.heading3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Purchased (${totals.purchasedCount} items)',
                      style: AppTextStyles.captionMicro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      'Est. ${SampleShoppingListData.formatPeso(totals.estimatedPurchasedCost)}',
                      style: AppTextStyles.heading3.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (totals.hasUnpricedItems) ...[
            AppSpacing.vXs,
            Text(
              'Excludes ${totals.unpricedItemCount} '
              '${totals.unpricedItemCount == 1 ? 'item' : 'items'} without valid price data.',
              style: AppTextStyles.captionMicro,
            ),
          ],
        ],
      ),
    );
  }
}
