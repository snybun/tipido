import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_comparison_data.dart';
import '../models/comparison_models.dart';

class StoreListingCard extends StatelessWidget {
  const StoreListingCard({
    super.key,
    required this.listing,
    this.isCheapest = false,
    this.differenceFromLowest,
    this.savingsVsHighest,
  });

  final StorePriceListing listing;
  final bool isCheapest;
  final double? differenceFromLowest;
  final double? savingsVsHighest;

  @override
  Widget build(BuildContext context) {
    final priceText = listing.hasValidPrice
        ? SampleComparisonData.formatPeso(listing.samplePrice!)
        : 'Price unavailable';

    final cardStyle = !listing.hasValidPrice
        ? TipidoCardStyle.inset
        : isCheapest
            ? TipidoCardStyle.accentTint
            : TipidoCardStyle.raised;

    return TipidoCard(
      style: cardStyle,
      padding: AppSpacing.cardCompactPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isCheapest) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 3,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.accentPrimary,
                      borderRadius: AppRadius.full,
                    ),
                    child: Text(
                      'CHEAPEST OPTION',
                      style: AppTextStyles.captionMicro.copyWith(
                        color: AppColors.textOnAccent,
                      ),
                    ),
                  ),
                  AppSpacing.vXs,
                ],
                Text(listing.storeName, style: AppTextStyles.bodyMedium),
                AppSpacing.vXxs,
                Text(
                  '${listing.branchLabel} · ${listing.distanceKm.toStringAsFixed(1)} km away',
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  listing.availability.label,
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.hSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                priceText,
                style: listing.hasValidPrice
                    ? AppTextStyles.heading3
                    : AppTextStyles.bodySmall,
              ),
              if (differenceFromLowest != null) ...[
                AppSpacing.vXxs,
                Text(
                  differenceFromLowest == 0
                      ? (savingsVsHighest != null && savingsVsHighest! > 0
                          ? 'Save ${SampleComparisonData.formatPeso(savingsVsHighest!)} vs highest'
                          : 'Lowest price')
                      : '+${SampleComparisonData.formatPeso(differenceFromLowest!)} vs lowest',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: differenceFromLowest == 0
                        ? AppColors.textAccent
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
