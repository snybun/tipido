import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_brand_mark.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../auth/models/auth_user.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.user,
    this.leading,
    this.onNotificationsPressed,
    this.hasUnreadNotifications = true,
  });

  final AuthUser? user;
  final Widget? leading;
  final VoidCallback? onNotificationsPressed;
  final bool hasUnreadNotifications;

  String get _greetingName {
    final rawName = user?.displayName?.trim();
    if (rawName != null && rawName.isNotEmpty) {
      return rawName.split(RegExp(r'\s+')).first;
    }
    final email = user?.email.trim();
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Smart Saver';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leading != null) ...[
          leading!,
          AppSpacing.hSm,
        ],
        const TipidoBrandMark(size: 32, glyphSize: 18, borderRadius: 10),
        AppSpacing.hXs,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Hi, $_greetingName',
                style: AppTextStyles.heading3,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Text(
                'Tipido Smart Saver',
                style: AppTextStyles.captionMicro,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        AppSpacing.hSm,
        Stack(
          clipBehavior: Clip.none,
          children: [
            TipidoIconButton(
              tooltip: 'Notifications',
              icon: const TipidoIcon(
                AppAssets.iconBell,
                size: 22,
              ),
              onPressed: onNotificationsPressed,
            ),
            if (hasUnreadNotifications)
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accentPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
