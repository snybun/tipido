import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../models/dashboard_models.dart';

class CategoryChipCard extends StatelessWidget {
  const CategoryChipCard({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
  });

  final DashboardCategory category;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 62,
            height: 54,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.accentSoft : AppColors.bgSurface,
              borderRadius: AppRadius.button,
              border: Border.all(
                color: isSelected
                    ? AppColors.accentPrimary
                    : AppColors.borderHighlight,
              ),
              boxShadow: AppShadows.buttonRaised,
            ),
            alignment: Alignment.center,
            child: TipidoIcon(
              category.iconAsset,
              size: 22,
              color: isSelected
                  ? AppColors.textAccent
                  : AppColors.accentPrimary,
            ),
          ),
          AppSpacing.vXs,
          Text(
            category.label,
            style: AppTextStyles.captionMicro.copyWith(
              color: isSelected ? AppColors.textAccent : AppColors.textPrimary,
              fontWeight:
                  isSelected ? AppFontWeights.semiBold : AppFontWeights.medium,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
