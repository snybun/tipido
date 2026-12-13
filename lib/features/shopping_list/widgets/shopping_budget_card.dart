import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../budget/models/budget_models.dart';
import '../data/sample_shopping_list_data.dart';
import '../models/shopping_list_models.dart';

class ShoppingBudgetCard extends StatelessWidget {
  const ShoppingBudgetCard({
    super.key,
    required this.comparison,
    required this.selectedPeriod,
    required this.onSelectPeriod,
    this.unpricedPlannedCount = 0,
    this.onManageBudget,
  });

  final ShoppingBudgetComparison comparison;
  final BudgetPeriod selectedPeriod;
  final ValueChanged<BudgetPeriod> onSelectPeriod;
  final int unpricedPlannedCount;
  final VoidCallback? onManageBudget;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: comparison.exceedsBudget
          ? TipidoCardStyle.raised
          : TipidoCardStyle.accentTint,
      padding: AppSpacing.cardCompactPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                const Text(
                  'BUDGET IMPACT',
                  style: AppTextStyles.accentEyebrow,
                ),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: BudgetPeriod.values.map((period) {
                    final selected = period == selectedPeriod;
                    return GestureDetector(
                      onTap: () => onSelectPeriod(period),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.accentPrimary
                              : AppColors.bgSurface,
                          borderRadius: AppRadius.full,
                          border: Border.all(
                            color: selected
                                ? AppColors.accentPrimary
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Text(
                          period.label,
                          style: AppTextStyles.captionMicro.copyWith(
                            fontSize: 10,
                            color: selected
                                ? AppColors.textOnAccent
                                : AppColors.textSecondary,
                            fontWeight: selected
                                ? AppFontWeights.semiBold
                                : AppFontWeights.medium,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          AppSpacing.vSm,
          if (!comparison.hasBudget) ...[
            Text(
              'No ${selectedPeriod.label.toLowerCase()} budget set',
              style: AppTextStyles.heading3,
            ),
            AppSpacing.vXxs,
            Text(
              'Estimated planned purchases total '
              '${SampleShoppingListData.formatPeso(comparison.plannedShoppingCost)}. '
              'Set a ${selectedPeriod.label.toLowerCase()} budget to check remaining balance.',
              style: AppTextStyles.bodySmall,
            ),
            if (onManageBudget != null) ...[
              AppSpacing.vSm,
              TipidoSecondaryButton(
                label: 'Set ${selectedPeriod.label} Budget',
                onPressed: onManageBudget,
              ),
            ],
          ] else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REMAINING AFTER PLANNED',
                        style: AppTextStyles.eyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppSpacing.vXxs,
                      Text(
                        SampleShoppingListData.formatPeso(
                          comparison.remainingAfterPlanned!,
                        ),
                        style: AppTextStyles.heading1.copyWith(
                          color: comparison.exceedsBudget
                              ? AppColors.statusDanger
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.hXs,
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: comparison.exceedsBudget
                          ? AppColors.statusDanger.withValues(alpha: 0.14)
                          : AppColors.bgSurface,
                      borderRadius: AppRadius.full,
                    ),
                    child: Text(
                      comparison.exceedsBudget
                          ? 'Over by ${SampleShoppingListData.formatPeso(comparison.shortfallAmount)}'
                          : 'Within Budget',
                      style: AppTextStyles.captionMicro.copyWith(
                        color: comparison.exceedsBudget
                            ? AppColors.statusDanger
                            : AppColors.textAccent,
                        fontWeight: AppFontWeights.semiBold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.vSm,
            const Divider(height: 1),
            AppSpacing.vSm,
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available ${selectedPeriod.label} Budget',
                        style: AppTextStyles.captionMicro,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppSpacing.vXxs,
                      Text(
                        SampleShoppingListData.formatPeso(
                          comparison.availableBudgetBefore!,
                        ),
                        style: AppTextStyles.heading3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Est. Planned Cost',
                        style: AppTextStyles.captionMicro,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppSpacing.vXxs,
                      Text(
                        SampleShoppingListData.formatPeso(
                          comparison.plannedShoppingCost,
                        ),
                        style: AppTextStyles.heading3.copyWith(
                          color: comparison.exceedsBudget
                              ? AppColors.statusDanger
                              : AppColors.textAccent,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (unpricedPlannedCount > 0) ...[
              AppSpacing.vXs,
              Text(
                'Note: $unpricedPlannedCount planned '
                '${unpricedPlannedCount == 1 ? 'item has' : 'items have'} no valid price estimate yet.',
                style: AppTextStyles.captionMicro.copyWith(
                  color: AppColors.statusWarning,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
