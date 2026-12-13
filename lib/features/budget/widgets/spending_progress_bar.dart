import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/budget_models.dart';

class SpendingProgressBar extends StatelessWidget {
  const SpendingProgressBar({
    super.key,
    required this.summary,
  });

  final BudgetPeriodSummary summary;

  Color _fillColor(BudgetLimitStatus status) {
    switch (status) {
      case BudgetLimitStatus.onTrack:
        return AppColors.accentPrimary;
      case BudgetLimitStatus.nearLimit:
        return AppColors.statusWarning;
      case BudgetLimitStatus.overBudget:
        return AppColors.statusDanger;
      case BudgetLimitStatus.noBudget:
        return AppColors.borderSubtle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fillColor = _fillColor(summary.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: AppRadius.full,
          child: Container(
            height: 8,
            width: double.infinity,
            color: AppColors.bgSurfaceInset,
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              widthFactor: summary.usedRatio,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: AppRadius.full,
                ),
              ),
            ),
          ),
        ),
        AppSpacing.vXs,
        Row(
          children: [
            Expanded(
              child: Text(
                '${summary.usedPercent}% of budget used',
                style: AppTextStyles.captionMicro.copyWith(
                  color: summary.isOverBudget
                      ? AppColors.statusDanger
                      : AppColors.textSecondary,
                  fontWeight: summary.isOverBudget
                      ? AppFontWeights.semiBold
                      : AppFontWeights.regular,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            AppSpacing.hXs,
            Text(
              summary.timeRemainingLabel,
              style: AppTextStyles.captionMicro,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ],
    );
  }
}
