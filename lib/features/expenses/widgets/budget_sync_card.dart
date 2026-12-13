import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../budget/data/sample_budget_data.dart';
import '../../budget/models/budget_models.dart';

class BudgetSyncCard extends StatelessWidget {
  const BudgetSyncCard({
    super.key,
    required this.dailySummary,
    required this.monthlySummary,
    this.onOpenBudget,
  });

  final BudgetPeriodSummary dailySummary;
  final BudgetPeriodSummary monthlySummary;
  final VoidCallback? onOpenBudget;

  @override
  Widget build(BuildContext context) {
    final hasAnyLimit = dailySummary.hasBudget || monthlySummary.hasBudget;

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onOpenBudget,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.sync_rounded,
                size: 15,
                color: AppColors.textAccent,
              ),
              AppSpacing.hXs,
              const Expanded(
                child: Text(
                  'SYNCED WITH BUDGET ASSISTANT',
                  style: AppTextStyles.accentEyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onOpenBudget != null)
                Text(
                  'View Budget',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textAccent,
                    fontWeight: AppFontWeights.semiBold,
                  ),
                ),
            ],
          ),
          AppSpacing.vSm,
          if (!hasAnyLimit)
            const Text(
              'No daily or monthly budget limits are set yet. Expenses still sync automatically once you configure a budget.',
              style: AppTextStyles.bodySmall,
            )
          else
            Row(
              children: [
                Expanded(
                  child: _BudgetSyncPill(
                    label: 'Daily Left',
                    summary: dailySummary,
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: _BudgetSyncPill(
                    label: 'Monthly Left',
                    summary: monthlySummary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _BudgetSyncPill extends StatelessWidget {
  const _BudgetSyncPill({
    required this.label,
    required this.summary,
  });

  final String label;
  final BudgetPeriodSummary summary;

  @override
  Widget build(BuildContext context) {
    final valueText = summary.hasBudget
        ? SampleBudgetData.formatPeso(summary.remainingBalance ?? 0)
        : 'Not set';

    final valueColor = !summary.hasBudget
        ? AppColors.textSecondary
        : summary.isOverBudget
            ? AppColors.statusDanger
            : summary.status == BudgetLimitStatus.nearLimit
                ? AppColors.statusWarning
                : AppColors.textAccent;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgSurfaceInset,
        borderRadius: AppRadius.small,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.captionMicro,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXxs,
          Text(
            valueText,
            style: AppTextStyles.heading3.copyWith(color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (summary.hasBudget)
            Text(
              '${summary.usedPercent}% of ${SampleBudgetData.formatPeso(summary.limit!)}',
              style: AppTextStyles.captionMicro,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
