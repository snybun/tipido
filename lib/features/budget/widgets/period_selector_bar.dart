import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/budget_models.dart';

class PeriodSelectorBar extends StatelessWidget {
  const PeriodSelectorBar({
    super.key,
    required this.selectedPeriod,
    required this.onSelected,
  });

  final BudgetPeriod selectedPeriod;
  final ValueChanged<BudgetPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgSurfaceInset,
        borderRadius: AppRadius.full,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: BudgetPeriod.values.map((period) {
          final isSelected = period == selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs,
                  horizontal: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentPrimary
                      : Colors.transparent,
                  borderRadius: AppRadius.full,
                ),
                alignment: Alignment.center,
                child: Text(
                  period.label,
                  style: AppTextStyles.captionMicro.copyWith(
                    color: isSelected
                        ? AppColors.textOnAccent
                        : AppColors.textSecondary,
                    fontWeight: isSelected
                        ? AppFontWeights.semiBold
                        : AppFontWeights.medium,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
