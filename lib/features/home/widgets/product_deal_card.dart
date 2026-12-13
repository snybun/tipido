import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_dashboard_data.dart';
import '../models/dashboard_models.dart';

class ProductDealCard extends StatelessWidget {
  const ProductDealCard({
    super.key,
    required this.product,
    this.onTap,
    this.width,
  });

  final DashboardProduct product;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final card = TipidoCard(
      style: TipidoCardStyle.raised,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AppSpacing.vXs,
          Text(
            product.name,
            style: AppTextStyles.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXxs,
          Text(
            '${SampleDashboardData.formatPeso(product.samplePrice)} · ${product.storeName}',
            style: AppTextStyles.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (width == null) {
      return card;
    }

    return SizedBox(width: width, child: card);
  }
}
