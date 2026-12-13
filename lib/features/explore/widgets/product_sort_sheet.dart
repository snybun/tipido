import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/product.dart';

class ProductSortSheet extends StatelessWidget {
  const ProductSortSheet({
    super.key,
    required this.selectedOption,
    required this.onSelected,
  });

  final ProductSortOption selectedOption;
  final ValueChanged<ProductSortOption> onSelected;

  static Future<void> show(
    BuildContext context, {
    required ProductSortOption selectedOption,
    required ValueChanged<ProductSortOption> onSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      builder: (_) => ProductSortSheet(
        selectedOption: selectedOption,
        onSelected: (option) {
          Navigator.of(context).pop();
          onSelected(option);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: AppRadius.full,
                ),
              ),
            ),
            AppSpacing.vMd,
            const Text('Sort Products', style: AppTextStyles.heading3),
            AppSpacing.vSm,
            for (final option in ProductSortOption.values) ...[
              GestureDetector(
                onTap: () => onSelected(option),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: option == selectedOption
                        ? AppColors.accentSoft
                        : AppColors.bgSurfaceElevated,
                    borderRadius: AppRadius.button,
                    border: Border.all(
                      color: option == selectedOption
                          ? AppColors.accentPrimary
                          : AppColors.borderSubtle,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          option.label,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: option == selectedOption
                                ? AppColors.textAccent
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (option == selectedOption)
                        const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: AppColors.textAccent,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

