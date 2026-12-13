import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../data/sample_dashboard_data.dart';
import '../models/dashboard_models.dart';

class RecentProductRow extends StatelessWidget {
  const RecentProductRow({
    super.key,
    required this.product,
    this.onTap,
  });

  final DashboardProduct product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.bgSurfaceInset,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            alignment: Alignment.center,
            child: TipidoIcon(
              product.iconAsset,
              size: TipidoIconSizes.sm,
              color: AppColors.accentPrimary,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name,
                  style: AppTextStyles.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppSpacing.vXxs,
                Text(
                  '${product.storeCount} stores · Sample price',
                  style: AppTextStyles.captionMicro,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          AppSpacing.hSm,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                SampleDashboardData.formatPeso(product.samplePrice),
                style: AppTextStyles.labelButton,
              ),
              AppSpacing.vXxs,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xxs,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: AppRadius.full,
                ),
                child: Text(
                  'Save ${SampleDashboardData.formatPeso(product.sampleSavings)}',
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textAccent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
