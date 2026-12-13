import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../models/budget_models.dart';

class BudgetReminderBanner extends StatelessWidget {
  const BudgetReminderBanner({
    super.key,
    required this.reminders,
    required this.remindersEnabled,
    this.onConfigure,
  });

  final List<BudgetReminder> reminders;
  final bool remindersEnabled;
  final VoidCallback? onConfigure;

  Color _accentFor(BudgetReminderLevel level) {
    switch (level) {
      case BudgetReminderLevel.info:
        return AppColors.textAccent;
      case BudgetReminderLevel.warning:
        return AppColors.statusWarning;
      case BudgetReminderLevel.danger:
        return AppColors.statusDanger;
    }
  }

  IconData _iconFor(BudgetReminderLevel level) {
    switch (level) {
      case BudgetReminderLevel.info:
        return Icons.notifications_active_outlined;
      case BudgetReminderLevel.warning:
        return Icons.warning_amber_rounded;
      case BudgetReminderLevel.danger:
        return Icons.error_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!remindersEnabled) {
      return TipidoCard(
        style: TipidoCardStyle.inset,
        padding: AppSpacing.cardCompactPadding,
        onTap: onConfigure,
        child: const Row(
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 18,
              color: AppColors.textSecondary,
            ),
            AppSpacing.hSm,
            Expanded(
              child: Text(
                'Budget limit reminders are paused. Tap to enable alerts.',
                style: AppTextStyles.captionMicro,
              ),
            ),
          ],
        ),
      );
    }

    if (reminders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (var i = 0; i < reminders.length; i++) ...[
          _ReminderItemCard(
            reminder: reminders[i],
            accentColor: _accentFor(reminders[i].level),
            icon: _iconFor(reminders[i].level),
            onTap: onConfigure,
          ),
          if (i < reminders.length - 1) AppSpacing.vXs,
        ],
      ],
    );
  }
}

class _ReminderItemCard extends StatelessWidget {
  const _ReminderItemCard({
    required this.reminder,
    required this.accentColor,
    required this.icon,
    this.onTap,
  });

  final BudgetReminder reminder;
  final Color accentColor;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = reminder.level == BudgetReminderLevel.info
        ? TipidoCardStyle.accentTint
        : TipidoCardStyle.raised;

    return TipidoCard(
      style: style,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: AppRadius.small,
            ),
            child: Icon(icon, size: 18, color: accentColor),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: accentColor,
                    fontWeight: AppFontWeights.semiBold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reminder.message,
                  style: AppTextStyles.captionMicro.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
