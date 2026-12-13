import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_dashboard_data.dart';
import '../models/dashboard_models.dart';

class BudgetOverviewCard extends StatelessWidget {
  const BudgetOverviewCard({
    super.key,
    required this.summary,
    this.onTap,
  });

  final DashboardBudgetSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'MONTHLY BUDGET',
            style: AppTextStyles.eyebrow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXs,
          Text(
            SampleDashboardData.formatPeso(summary.monthlySpent),
            style: AppTextStyles.heading2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXs,
          ClipRRect(
            borderRadius: AppRadius.full,
            child: Container(
              height: 6,
              width: double.infinity,
              color: AppColors.bgSurfaceInset,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: summary.usedRatio,
                child: Container(
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.accentPrimary,
                    borderRadius: AppRadius.full,
                  ),
                ),
              ),
            ),
          ),
          AppSpacing.vXs,
          Text(
            'of ${SampleDashboardData.formatPeso(summary.monthlyLimit)} · ${summary.usedPercent}% used',
            style: AppTextStyles.captionMicro,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
