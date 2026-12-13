import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../budget/data/sample_budget_data.dart';
import '../models/notification_models.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.notification,
    required this.referenceDate,
    this.onTap,
    this.onToggleRead,
    this.onDismiss,
    this.onAction,
  });

  final AppNotification notification;
  final DateTime referenceDate;
  final VoidCallback? onTap;
  final VoidCallback? onToggleRead;
  final VoidCallback? onDismiss;
  final VoidCallback? onAction;

  Color _accentColor(NotificationSeverity severity) {
    switch (severity) {
      case NotificationSeverity.info:
        return AppColors.textAccent;
      case NotificationSeverity.warning:
        return AppColors.statusWarning;
      case NotificationSeverity.alert:
        return AppColors.statusDanger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor(notification.severity);
    final dateLabel = SampleBudgetData.formatShortDate(
      notification.createdAt,
      referenceDate,
    );

    return TipidoCard(
      style: notification.isRead
          ? TipidoCardStyle.inset
          : TipidoCardStyle.raised,
      padding: AppSpacing.cardCompactPadding,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: AppRadius.button,
            ),
            child: Icon(
              notification.type.icon,
              size: 19,
              color: accent,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!notification.isRead) ...[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        '${notification.type.label.toUpperCase()} · $dateLabel',
                        style: AppTextStyles.captionMicro.copyWith(
                          color: notification.isRead
                              ? AppColors.textSecondary
                              : accent,
                          fontWeight: AppFontWeights.semiBold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onDismiss != null)
                      IconButton(
                        tooltip: 'Dismiss notification',
                        onPressed: onDismiss,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                AppSpacing.vXxs,
                Text(
                  notification.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: notification.isRead
                        ? AppFontWeights.medium
                        : AppFontWeights.semiBold,
                    color: notification.isRead
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
                AppSpacing.vXxs,
                Text(
                  notification.message,
                  style: AppTextStyles.bodySmall,
                ),
                if (notification.actionLabel != null || onToggleRead != null) ...[
                  AppSpacing.vXs,
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      if (notification.actionLabel != null && onAction != null)
                        GestureDetector(
                          onTap: onAction,
                          child: Text(
                            notification.actionLabel!,
                            style: AppTextStyles.captionMicro.copyWith(
                              color: AppColors.textAccent,
                              fontWeight: AppFontWeights.semiBold,
                            ),
                          ),
                        ),
                      if (onToggleRead != null)
                        GestureDetector(
                          onTap: onToggleRead,
                          child: Text(
                            notification.isRead ? 'Mark unread' : 'Mark as read',
                            style: AppTextStyles.captionMicro.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: AppFontWeights.medium,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
