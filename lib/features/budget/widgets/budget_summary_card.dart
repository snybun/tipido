import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_budget_data.dart';
import '../models/budget_models.dart';

class BudgetSummaryCard extends StatelessWidget {
  const BudgetSummaryCard({
    super.key,
    required this.periodSummaries,
    required this.selectedPeriod,
    required this.onSelectPeriod,
  });

  final List<BudgetPeriodSummary> periodSummaries;
  final BudgetPeriod selectedPeriod;
  final ValueChanged<BudgetPeriod> onSelectPeriod;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('BUDGET PERIOD SUMMARIES', style: AppTextStyles.eyebrow),
          AppSpacing.vXxs,
          const Text(
            'Each spending period is calculated independently for its own timeframe.',
            style: AppTextStyles.captionMicro,
          ),
          AppSpacing.vSm,
          for (var i = 0; i < periodSummaries.length; i++) ...[
            _PeriodSummaryRow(
              summary: periodSummaries[i],
              isSelected: periodSummaries[i].period == selectedPeriod,
              onTap: () => onSelectPeriod(periodSummaries[i].period),
            ),
            if (i < periodSummaries.length - 1) ...[
              AppSpacing.vXs,
              const Divider(height: 1),
              AppSpacing.vXs,
            ],
          ],
        ],
      ),
    );
  }
}

class _PeriodSummaryRow extends StatelessWidget {
  const _PeriodSummaryRow({
    required this.summary,
    required this.isSelected,
    required this.onTap,
  });

  final BudgetPeriodSummary summary;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = summary.status == BudgetLimitStatus.overBudget
        ? AppColors.statusDanger
        : summary.status == BudgetLimitStatus.nearLimit
            ? AppColors.statusWarning
            : AppColors.textAccent;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.small,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accentPrimary
                    : AppColors.borderSubtle,
                shape: BoxShape.circle,
              ),
            ),
            AppSpacing.hSm,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${summary.period.label} · ${summary.windowLabel}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: isSelected
                          ? AppFontWeights.semiBold
                          : AppFontWeights.medium,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppSpacing.vXxs,
                  Text(
                    summary.hasBudget
                        ? 'Spent ${SampleBudgetData.formatPeso(summary.totalExpenses)} of ${SampleBudgetData.formatPeso(summary.limit!)}'
                        : 'Spent ${SampleBudgetData.formatPeso(summary.totalExpenses)} · No limit set',
                    style: AppTextStyles.captionMicro,
                  ),
                ],
              ),
            ),
            AppSpacing.hSm,
            Flexible(
              child: Text(
                summary.hasBudget
                    ? (summary.isOverBudget
                        ? '-${SampleBudgetData.formatPeso(summary.overBudgetAmount)}'
                        : '${SampleBudgetData.formatPeso(summary.remainingBalance ?? 0)} left')
                    : 'Set limit',
                style: AppTextStyles.captionMicro.copyWith(
                  color:
                      summary.hasBudget ? statusColor : AppColors.textSecondary,
                  fontWeight: AppFontWeights.semiBold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryBreakdownCard extends StatelessWidget {
  const CategoryBreakdownCard({
    super.key,
    required this.period,
    required this.categories,
  });

  final BudgetPeriod period;
  final List<CategorySpend> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return TipidoCard(
        style: TipidoCardStyle.inset,
        padding: AppSpacing.cardCompactPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('SPENDING BY CATEGORY', style: AppTextStyles.eyebrow),
            AppSpacing.vXs,
            Text(
              'No categorized expenses in this ${period.label.toLowerCase()} period yet.',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      );
    }

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SPENDING BY CATEGORY', style: AppTextStyles.eyebrow),
          AppSpacing.vSm,
          for (var i = 0; i < categories.length; i++) ...[
            _CategoryRow(item: categories[i]),
            if (i < categories.length - 1) AppSpacing.vSm,
          ],
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.item});

  final CategorySpend item;

  @override
  Widget build(BuildContext context) {
    final percent = (item.shareRatio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              item.category.icon,
              size: 16,
              color: AppColors.textAccent,
            ),
            AppSpacing.hXs,
            Expanded(
              child: Text(
                item.category.label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: AppFontWeights.medium,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Flexible(
              child: Text(
                '${SampleBudgetData.formatPeso(item.amount)} · $percent%',
                style: AppTextStyles.captionMicro.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: AppFontWeights.semiBold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: AppRadius.full,
          child: Container(
            height: 6,
            width: double.infinity,
            color: AppColors.bgSurfaceInset,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: item.shareRatio,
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
      ],
    );
  }
}
