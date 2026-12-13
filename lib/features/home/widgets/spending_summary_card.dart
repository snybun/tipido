import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../data/sample_dashboard_data.dart';
import '../models/dashboard_models.dart';

class SpendingSummaryCard extends StatelessWidget {
  const SpendingSummaryCard({
    super.key,
    required this.summary,
    this.onTap,
  });

  final DashboardBudgetSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: TipidoCardStyle.accentTint,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'TOTAL SAVINGS',
            style: AppTextStyles.accentEyebrow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXs,
          Text(
            SampleDashboardData.formatPeso(summary.totalSavings),
            style: AppTextStyles.heading2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXs,
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xxs,
            ),
            decoration: const BoxDecoration(
              color: AppColors.accentPrimary,
              borderRadius: AppRadius.full,
            ),
            child: Text(
              summary.savingsBadge,
              style: AppTextStyles.captionMicro.copyWith(
                color: AppColors.textOnAccent,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
