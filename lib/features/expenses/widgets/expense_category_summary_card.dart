import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../budget/data/sample_budget_data.dart';
import '../models/expense_models.dart';

class ExpenseCategorySummaryCard extends StatelessWidget {
  const ExpenseCategorySummaryCard({
    super.key,
    required this.categories,
    required this.filterLabel,
    this.selectedCategory,
    this.onSelectCategory,
  });

  final List<CategorySpend> categories;
  final String filterLabel;
  final ExpenseCategory? selectedCategory;
  final ValueChanged<ExpenseCategory?>? onSelectCategory;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return TipidoCard(
        style: TipidoCardStyle.inset,
        padding: AppSpacing.cardCompactPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('CATEGORIZED SPENDING', style: AppTextStyles.eyebrow),
            AppSpacing.vXs,
            Text(
              'No categorized spending recorded for $filterLabel.',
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
          Row(
            children: [
              const Expanded(
                child: Text(
                  'CATEGORIZED SPENDING',
                  style: AppTextStyles.eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppSpacing.hXs,
              Text(
                selectedCategory != null ? 'Tap to reset' : filterLabel,
                style: AppTextStyles.captionMicro,
              ),
            ],
          ),
          AppSpacing.vSm,
          for (var i = 0; i < categories.length; i++) ...[
            _CategorySummaryRow(
              item: categories[i],
              isSelected: categories[i].category == selectedCategory,
              onTap: onSelectCategory == null
                  ? null
                  : () {
                      final tapped = categories[i].category;
                      onSelectCategory!(
                        tapped == selectedCategory ? null : tapped,
                      );
                    },
            ),
            if (i < categories.length - 1) AppSpacing.vSm,
          ],
        ],
      ),
    );
  }
}

class _CategorySummaryRow extends StatelessWidget {
  const _CategorySummaryRow({
    required this.item,
    required this.isSelected,
    this.onTap,
  });

  final CategorySpend item;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final percent = (item.shareRatio * 100).round();

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.small,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  item.category.icon,
                  size: 16,
                  color: isSelected
                      ? AppColors.accentPrimary
                      : AppColors.textAccent,
                ),
                AppSpacing.hXs,
                Expanded(
                  child: Text(
                    '${item.category.label} (${item.transactionCount})',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isSelected
                          ? AppColors.textAccent
                          : AppColors.textPrimary,
                      fontWeight: isSelected
                          ? AppFontWeights.semiBold
                          : AppFontWeights.medium,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppSpacing.hXs,
                Text(
                  '${SampleBudgetData.formatPeso(item.amount)} · $percent%',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: AppFontWeights.semiBold,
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
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentPressed
                          : AppColors.accentPrimary,
                      borderRadius: AppRadius.full,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
