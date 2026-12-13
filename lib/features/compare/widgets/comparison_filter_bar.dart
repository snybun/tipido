import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/comparison_models.dart';

class ComparisonFilterBar extends StatelessWidget {
  const ComparisonFilterBar({
    super.key,
    required this.sortOption,
    required this.inStockOnly,
    required this.onSortChanged,
    required this.onToggleInStockOnly,
  });

  final ComparisonSortOption sortOption;
  final bool inStockOnly;
  final ValueChanged<ComparisonSortOption> onSortChanged;
  final VoidCallback onToggleInStockOnly;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          for (final option in ComparisonSortOption.values) ...[
            _Chip(
              label: option.label,
              isSelected: sortOption == option,
              onTap: () => onSortChanged(option),
            ),
            AppSpacing.hXs,
          ],
          _Chip(
            label: 'In Stock Only',
            isSelected: inStockOnly,
            onTap: onToggleInStockOnly,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentPrimary : AppColors.bgSurface,
          borderRadius: AppRadius.full,
          border: Border.all(
            color: isSelected
                ? AppColors.accentPrimary
                : AppColors.borderSubtle,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.captionMicro.copyWith(
            color: isSelected ? AppColors.textOnAccent : AppColors.textPrimary,
            fontWeight:
                isSelected ? AppFontWeights.semiBold : AppFontWeights.medium,
          ),
        ),
      ),
    );
  }
}
