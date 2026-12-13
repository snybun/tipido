import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../budget/data/sample_budget_data.dart';
import '../models/expense_models.dart';

class ExpenseHistoryTile extends StatelessWidget {
  const ExpenseHistoryTile({
    super.key,
    required this.expense,
    required this.referenceDate,
    required this.onEdit,
    required this.onDelete,
  });

  final BudgetExpense expense;
  final DateTime referenceDate;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      expense.category.label,
      SampleBudgetData.formatShortDate(expense.date, referenceDate),
      if (expense.note != null && expense.note!.isNotEmpty) expense.note!,
    ];

    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onEdit,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: AppRadius.button,
            ),
            child: Icon(
              expense.category.icon,
              size: 19,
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
                    fontWeight: AppFontWeights.semiBold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  subtitleParts.join(' · '),
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppSpacing.hXs,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '-${SampleBudgetData.formatPeso(expense.amount)}',
                style: AppTextStyles.labelButton,
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit ${expense.title}',
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 26,
                      minHeight: 26,
                    ),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete ${expense.title}',
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 26,
                      minHeight: 26,
                    ),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
