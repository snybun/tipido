import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_comparison_data.dart';
import '../utils/price_comparison_calculator.dart';

class ComparisonSummaryCard extends StatelessWidget {
  const ComparisonSummaryCard({
    super.key,
    required this.summary,
  });

  final ComparisonSummary summary;

  @override
  Widget build(BuildContext context) {
    if (!summary.hasComparablePrices) {
      return const SizedBox.shrink();
    }

    final lowestListing = summary.lowestListing!;
    final highestPrice = summary.highestPrice;

    return TipidoCard(
      style: TipidoCardStyle.elevated,
      padding: AppSpacing.cardCompactPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('LOWEST PRICE', style: AppTextStyles.eyebrow),
                    AppSpacing.vXxs,
                    Text(
                      SampleComparisonData.formatPeso(summary.lowestPrice!),
                      style: AppTextStyles.heading2,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      'at ${lowestListing.storeName}',
                      style: AppTextStyles.captionMicro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 52,
                color: AppColors.borderSubtle,
              ),
              AppSpacing.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'POTENTIAL SAVINGS',
                      style: AppTextStyles.accentEyebrow,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      SampleComparisonData.formatPeso(summary.potentialSavings),
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.textAccent,
                      ),
                    ),
                    AppSpacing.vXxs,
                    Text(
                      highestPrice != null && summary.potentialSavings > 0
                          ? 'vs ${SampleComparisonData.formatPeso(highestPrice)} highest'
                          : 'Same across stores',
                      style: AppTextStyles.captionMicro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          const Divider(),
          AppSpacing.vXs,
          Text(
            '${summary.pricedStoreCount} ${summary.pricedStoreCount == 1 ? 'store' : 'stores'} priced'
            '${summary.averagePrice != null ? ' · Avg ${SampleComparisonData.formatPeso(summary.averagePrice!)}' : ''}'
            '${summary.missingPriceCount > 0 ? ' · ${summary.missingPriceCount} unavailable' : ''}',
            style: AppTextStyles.captionMicro,
          ),
        ],
      ),
    );
  }
}
