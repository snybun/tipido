import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class SettingsPreferenceRow extends StatelessWidget {
  const SettingsPreferenceRow.chevron({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.onTap,
  })  : _isToggle = false,
        toggleValue = false,
        onToggleChanged = null;

  const SettingsPreferenceRow.toggle({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.toggleValue,
    required this.onToggleChanged,
  })  : _isToggle = true,
        trailingText = null,
        onTap = null;

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool _isToggle;
  final bool toggleValue;
  final ValueChanged<bool>? onToggleChanged;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: AppRadius.small,
            ),
            child: Icon(
              icon,
              size: 18,
              color: AppColors.textAccent,
            ),
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTextStyles.captionMicro,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.hXs,
          if (_isToggle)
            Switch(
              value: toggleValue,
              activeThumbColor: AppColors.accentPrimary,
              onChanged: onToggleChanged,
            )
          else ...[
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: AppTextStyles.captionMicro.copyWith(
                  color: AppColors.textAccent,
                  fontWeight: AppFontWeights.semiBold,
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ],
      ),
    );

    if (_isToggle || onTap == null) {
      return row;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.small,
      child: row,
    );
  }
}
