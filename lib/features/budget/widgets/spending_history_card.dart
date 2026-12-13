import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_budget_data.dart';
import '../models/budget_models.dart';

class SpendingHistoryCard extends StatelessWidget {
  const SpendingHistoryCard({
    super.key,
    required this.period,
    required this.bars,
    this.limit,
  });

  final BudgetPeriod period;
  final List<BudgetHistoryBar> bars;
  final double? limit;

  @override
  Widget build(BuildContext context) {
    final rangeLabel = bars.length >= 2
        ? '${bars.first.label}–${bars.last.label}'
        : '';
    final limitLabel = (limit != null && limit! > 0)
        ? 'Limit ₱${SampleBudgetData.formatCompactPeso(limit!)}'
        : 'No limit set';
    final subtitle = rangeLabel.isEmpty ? limitLabel : '$rangeLabel · $limitLabel';

    var maxAmount = limit ?? 0;
    for (final bar in bars) {
      maxAmount = math.max(maxAmount, bar.amount);
    }
    if (maxAmount <= 0) {
      maxAmount = 1;
    }

    const maxBarHeight = 76.0;

    return TipidoCard(
      style: TipidoCardStyle.raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  period.historyTitle,
                  style: AppTextStyles.heading3,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppSpacing.hSm,
              Flexible(
                flex: 2,
                child: Text(
                  subtitle,
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          AppSpacing.vMd,
          SizedBox(
            height: 118,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: bars.map((bar) {
                final ratio = (bar.amount / maxAmount).clamp(0.0, 1.0);
                final barHeight = bar.amount <= 0
                    ? 6.0
                    : math.max(10.0, ratio * maxBarHeight);
                final exceededLimit =
                    limit != null && limit! > 0 && bar.amount > limit!;
                final Color barColor;
                if (exceededLimit) {
                  barColor = AppColors.statusDanger;
                } else if (bar.isCurrent) {
                  barColor = AppColors.accentPrimary;
                } else {
                  barColor = AppColors.accentSoft;
                }

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          bar.amount <= 0
                              ? '0'
                              : SampleBudgetData.formatCompactPeso(bar.amount),
                          style: AppTextStyles.captionMicro.copyWith(
                            fontSize: 10,
                            color: bar.isCurrent
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: bar.isCurrent
                                ? AppFontWeights.semiBold
                                : AppFontWeights.regular,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: barHeight,
                          width: 24,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: AppRadius.small,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          bar.label,
                          style: AppTextStyles.captionMicro.copyWith(
                            fontSize: 11,
                            color: bar.isCurrent
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: bar.isCurrent
                                ? AppFontWeights.semiBold
                                : AppFontWeights.regular,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
