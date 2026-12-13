import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../models/notification_models.dart';

Future<NotificationPreferences?> showNotificationPreferencesSheet(
  BuildContext context, {
  required NotificationPreferences currentPreferences,
}) {
  return showModalBottomSheet<NotificationPreferences>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (context) => _NotificationPreferencesContent(
      currentPreferences: currentPreferences,
    ),
  );
}

class _NotificationPreferencesContent extends StatefulWidget {
  const _NotificationPreferencesContent({
    required this.currentPreferences,
  });

  final NotificationPreferences currentPreferences;

  @override
  State<_NotificationPreferencesContent> createState() =>
      _NotificationPreferencesContentState();
}

class _NotificationPreferencesContentState
    extends State<_NotificationPreferencesContent> {
  late NotificationPreferences _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.currentPreferences;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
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
            const Text('Notification Preferences', style: AppTextStyles.heading3),
            AppSpacing.vXxs,
            const Text(
              'Choose which Tipido alerts appear in your notification feed.',
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.vMd,
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PreferenceRow(
                      title: 'Budget Limit Reminders',
                      subtitle:
                          'Alert when daily, weekly, or monthly spending reaches or exceeds a limit',
                      value: _draft.budgetRemindersEnabled,
                      onChanged: (value) {
                        setState(
                          () => _draft = _draft.copyWith(
                            budgetRemindersEnabled: value,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _PreferenceRow(
                      title: 'Spending Reminders',
                      subtitle:
                          'Show summaries based on recorded daily or monthly expenses',
                      value: _draft.spendingRemindersEnabled,
                      onChanged: (value) {
                        setState(
                          () => _draft = _draft.copyWith(
                            spendingRemindersEnabled: value,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _PreferenceRow(
                      title: 'Shopping List Reminders',
                      subtitle:
                          'Remind about unpurchased items and planned budget impact',
                      value: _draft.shoppingRemindersEnabled,
                      onChanged: (value) {
                        setState(
                          () => _draft = _draft.copyWith(
                            shoppingRemindersEnabled: value,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _PreferenceRow(
                      title: 'Price Change Alerts',
                      subtitle:
                          'Alert only when updated store price data becomes available',
                      value: _draft.priceChangeAlertsEnabled,
                      onChanged: (value) {
                        setState(
                          () => _draft = _draft.copyWith(
                            priceChangeAlertsEnabled: value,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _PreferenceRow(
                      title: 'App Announcements',
                      subtitle: 'General Tipido updates and onboarding tips',
                      value: _draft.announcementsEnabled,
                      onChanged: (value) {
                        setState(
                          () => _draft = _draft.copyWith(
                            announcementsEnabled: value,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.vMd,
            TipidoPrimaryButton(
              label: 'Save Preferences',
              onPressed: () => Navigator.of(context).pop(_draft),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium),
                AppSpacing.vXxs,
                Text(subtitle, style: AppTextStyles.captionMicro),
              ],
            ),
          ),
          AppSpacing.hSm,
          Switch(
            value: value,
            activeThumbColor: AppColors.accentPrimary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
