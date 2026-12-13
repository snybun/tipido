import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/expense_models.dart';

class ExpenseCategoryPicker extends StatelessWidget {
  const ExpenseCategoryPicker({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final ExpenseCategory selectedCategory;
  final ValueChanged<ExpenseCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CATEGORY', style: AppTextStyles.eyebrow),
        AppSpacing.vXs,
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: ExpenseCategory.values.map((category) {
            final isSelected = category == selectedCategory;
            return ChoiceChip(
              avatar: Icon(
                category.icon,
                size: 16,
                color: isSelected
                    ? AppColors.textAccent
                    : AppColors.textSecondary,
              ),
              label: Text(category.label),
              selected: isSelected,
              onSelected: (_) => onSelected(category),
              selectedColor: AppColors.accentSoft,
              backgroundColor: AppColors.bgSurfaceInset,
              labelStyle: AppTextStyles.captionMicro.copyWith(
                color:
                    isSelected ? AppColors.textAccent : AppColors.textPrimary,
                fontWeight: isSelected
                    ? AppFontWeights.semiBold
                    : AppFontWeights.medium,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppColors.accentPrimary
                    : AppColors.borderSubtle,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
