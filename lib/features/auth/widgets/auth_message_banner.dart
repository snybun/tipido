import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

enum AuthMessageType {
  error,
  warning,
  success,
}

class AuthMessageBanner extends StatelessWidget {
  const AuthMessageBanner({
    super.key,
    required this.message,
    required this.type,
  });

  final String message;
  final AuthMessageType type;

  Color get _accentColor {
    switch (type) {
      case AuthMessageType.error:
        return AppColors.statusDanger;
      case AuthMessageType.warning:
        return AppColors.statusWarning;
      case AuthMessageType.success:
        return AppColors.statusSuccess;
    }
  }

  IconData get _icon {
    switch (type) {
      case AuthMessageType.error:
        return Icons.error_outline_rounded;
      case AuthMessageType.warning:
        return Icons.info_outline_rounded;
      case AuthMessageType.success:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: AppRadius.button,
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(_icon, size: 18, color: accent),
          ),
          AppSpacing.hXs,
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
