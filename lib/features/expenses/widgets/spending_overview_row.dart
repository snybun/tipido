import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../budget/data/sample_budget_data.dart';

class SpendingOverviewRow extends StatelessWidget {
  const SpendingOverviewRow({
    super.key,
    required this.dailyTotal,
    required this.dailyCount,
    this.monthlyTotal,
    this.monthlyCount,
    this.onTapDaily,
    this.onTapMonthly,
  });

  final double dailyTotal;
  final int dailyCount;
  final double? monthlyTotal;
  final int? monthlyCount;
  final VoidCallback? onTapDaily;
  final VoidCallback? onTapMonthly;

  @override
  Widget build(BuildContext context) {
    final dailyCard = _SpendingMetricCard(
      eyebrow: "TODAY'S SPENDING",
      amount: SampleBudgetData.formatPeso(dailyTotal),
      caption: '$dailyCount ${dailyCount == 1 ? 'expense' : 'expenses'} today',
      onTap: onTapDaily,
    );

    if (monthlyTotal == null) {
      return dailyCard;
    }

    final mCount = monthlyCount ?? 0;

    return Row(
      children: [
        Expanded(child: dailyCard),
        AppSpacing.hSm,
        Expanded(
          child: _SpendingMetricCard(
            eyebrow: 'MONTHLY SPENDING',
            amount: SampleBudgetData.formatPeso(monthlyTotal!),
            caption: '$mCount ${mCount == 1 ? 'expense' : 'expenses'} this month',
            accentHighlight: true,
            onTap: onTapMonthly,
          ),
        ),
      ],
    );
  }
}

class _SpendingMetricCard extends StatelessWidget {
  const _SpendingMetricCard({
    required this.eyebrow,
    required this.amount,
    required this.caption,
    this.accentHighlight = false,
    this.onTap,
  });

  final String eyebrow;
  final String amount;
  final String caption;
  final bool accentHighlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: accentHighlight
          ? TipidoCardStyle.accentTint
          : TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: accentHighlight
                ? AppTextStyles.accentEyebrow
                : AppTextStyles.eyebrow,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXs,
          Text(
            amount,
            style: AppTextStyles.heading2.copyWith(
              color: accentHighlight
                  ? AppColors.textAccent
                  : AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          AppSpacing.vXxs,
          Text(
            caption,
            style: AppTextStyles.captionMicro,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
