import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/product_category.dart';

class ExploreFilterBar extends StatelessWidget {
  const ExploreFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onlyBestSavings,
    required this.onCategorySelected,
    required this.onToggleBestSavings,
  });

  final List<ProductCategory> categories;
  final String? selectedCategoryId;
  final bool onlyBestSavings;
  final ValueChanged<String?> onCategorySelected;
  final VoidCallback onToggleBestSavings;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          _FilterPill(
            label: 'All',
            isSelected: selectedCategoryId == null && !onlyBestSavings,
            onTap: () {
              onCategorySelected(null);
              if (onlyBestSavings) {
                onToggleBestSavings();
              }
            },
          ),
          AppSpacing.hXs,
          _FilterPill(
            label: 'Save ₱15+',
            isSelected: onlyBestSavings,
            onTap: onToggleBestSavings,
          ),
          for (final category in categories) ...[
            AppSpacing.hXs,
            _FilterPill(
              label: category.name,
              isSelected: selectedCategoryId == category.id,
              onTap: () => onCategorySelected(
                selectedCategoryId == category.id ? null : category.id,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
          vertical: AppSpacing.xs,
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
