import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../data/sample_budget_data.dart';
import '../models/budget_models.dart';

class BudgetOverviewCard extends StatelessWidget {
  const BudgetOverviewCard({
    super.key,
    required this.summary,
    this.progressSection,
    this.onEditBudget,
  });

  final BudgetPeriodSummary summary;
  final Widget? progressSection;
  final VoidCallback? onEditBudget;

  Color _statusForeground(BudgetLimitStatus status) {
    switch (status) {
      case BudgetLimitStatus.onTrack:
        return AppColors.textAccent;
      case BudgetLimitStatus.nearLimit:
        return AppColors.statusWarning;
      case BudgetLimitStatus.overBudget:
        return AppColors.statusDanger;
      case BudgetLimitStatus.noBudget:
        return AppColors.textSecondary;
    }
  }

  Color _statusBackground(BudgetLimitStatus status) {
    switch (status) {
      case BudgetLimitStatus.onTrack:
        return AppColors.accentSoft;
      case BudgetLimitStatus.nearLimit:
        return AppColors.statusWarning.withValues(alpha: 0.14);
      case BudgetLimitStatus.overBudget:
        return AppColors.statusDanger.withValues(alpha: 0.14);
      case BudgetLimitStatus.noBudget:
        return AppColors.bgSurfaceInset;
    }
  }

  String _statusLabel(BudgetPeriodSummary summary) {
    switch (summary.status) {
      case BudgetLimitStatus.noBudget:
        return 'No Budget Set';
      case BudgetLimitStatus.overBudget:
        return 'Over by ${SampleBudgetData.formatPeso(summary.overBudgetAmount)}';
      case BudgetLimitStatus.nearLimit:
        final leftPercent = (100 - summary.usedPercent).clamp(0, 100);
        return 'Near Limit · $leftPercent% left';
      case BudgetLimitStatus.onTrack:
        final leftPercent = (100 - summary.usedPercent).clamp(0, 100);
        return 'On Track · $leftPercent% left';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!summary.hasBudget) {
      return TipidoCard(
        style: TipidoCardStyle.inset,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${summary.period.label.toUpperCase()} BUDGET NOT SET',
              style: AppTextStyles.eyebrow,
            ),
            AppSpacing.vXs,
            Text(
              'Set a ${summary.period.label.toLowerCase()} spending limit',
              style: AppTextStyles.heading3,
            ),
            AppSpacing.vXxs,
            Text(
              'You have spent ${SampleBudgetData.formatPeso(summary.totalExpenses)} '
              'during ${summary.windowLabel}. Set a limit to track remaining balance and progress.',
              style: AppTextStyles.bodySmall,
            ),
            if (onEditBudget != null) ...[
              AppSpacing.vMd,
              TipidoSecondaryButton(
                label: 'Set ${summary.period.label} Budget',
                onPressed: onEditBudget,
              ),
            ],
          ],
        ),
      );
    }

    final remaining = summary.remainingBalance ?? 0;

    return TipidoCard(
      style: TipidoCardStyle.raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REMAINING BALANCE',
                      style: AppTextStyles.eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      SampleBudgetData.formatPeso(remaining),
                      style: AppTextStyles.priceDisplay.copyWith(
                        fontSize: 28,
                        color: summary.isOverBudget
                            ? AppColors.statusDanger
                            : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AppSpacing.hSm,
              Flexible(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBackground(summary.status),
                    borderRadius: AppRadius.full,
                  ),
                  child: Text(
                    _statusLabel(summary),
                    style: AppTextStyles.captionMicro.copyWith(
                      color: _statusForeground(summary.status),
                      fontWeight: AppFontWeights.semiBold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          if (progressSection != null) ...[
            AppSpacing.vMd,
            progressSection!,
          ],
          AppSpacing.vMd,
          const Divider(height: 1),
          AppSpacing.vMd,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.period.availableBudgetLabel,
                      style: AppTextStyles.captionMicro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vXxs,
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          SampleBudgetData.formatPeso(summary.limit!),
                          style: AppTextStyles.heading3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (onEditBudget != null)
                          GestureDetector(
                            onTap: onEditBudget,
                            child: Text(
                              'Edit',
                              style: AppTextStyles.captionMicro.copyWith(
                                color: AppColors.textAccent,
                                fontWeight: AppFontWeights.semiBold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.hSm,
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Total Expenses',
                      style: AppTextStyles.captionMicro,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    AppSpacing.vXxs,
                    Text(
                      SampleBudgetData.formatPeso(summary.totalExpenses),
                      style: AppTextStyles.heading3.copyWith(
                        color: summary.isOverBudget
                            ? AppColors.statusDanger
                            : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
