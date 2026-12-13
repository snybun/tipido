import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_budget_data.dart';
import '../models/budget_models.dart';

class RecentExpensesCard extends StatelessWidget {
  const RecentExpensesCard({
    super.key,
    required this.expenses,
    required this.referenceDate,
    this.maxItems = 5,
    this.onDelete,
  });

  final List<BudgetExpense> expenses;
  final DateTime referenceDate;
  final int maxItems;
  final ValueChanged<BudgetExpense>? onDelete;

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return TipidoCard(
        style: TipidoCardStyle.inset,
        padding: AppSpacing.cardCompactPadding,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: AppRadius.button,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
            AppSpacing.hSm,
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No expenses recorded for this period',
                    style: AppTextStyles.bodyMedium,
                  ),
                  AppSpacing.vXxs,
                  Text(
                    'Add an expense below to update your remaining budget automatically.',
                    style: AppTextStyles.captionMicro,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final visible = expenses.take(maxItems).toList();

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      child: Column(
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            _ExpenseRow(
              expense: visible[i],
              referenceDate: referenceDate,
              onDelete: onDelete == null ? null : () => onDelete!(visible[i]),
            ),
            if (i < visible.length - 1) ...[
              AppSpacing.vSm,
              const Divider(height: 1),
              AppSpacing.vSm,
            ],
          ],
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({
    required this.expense,
    required this.referenceDate,
    this.onDelete,
  });

  final BudgetExpense expense;
  final DateTime referenceDate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: AppRadius.button,
          ),
          child: Icon(
            expense.category.icon,
            size: 18,
            color: AppColors.textAccent,
          ),
        ),
        AppSpacing.hSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: AppFontWeights.medium,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              AppSpacing.vXxs,
              Text(
                '${expense.category.label} · '
                '${SampleBudgetData.formatShortDate(expense.date, referenceDate)}',
                style: AppTextStyles.captionMicro,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        AppSpacing.hXs,
        Text(
          '-${SampleBudgetData.formatPeso(expense.amount)}',
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: AppFontWeights.semiBold,
          ),
        ),
        if (onDelete != null) ...[
          const SizedBox(width: AppSpacing.xxs),
          IconButton(
            tooltip: 'Remove expense',
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
