import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_icon.dart';

class LogoutButton extends StatefulWidget {
  const LogoutButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  State<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<LogoutButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: _isEnabled ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 48,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: _isPressed ? AppColors.bgSurfaceInset : AppColors.bgSurface,
          borderRadius: AppRadius.button,
          border: Border.all(
            color: _isPressed
                ? AppColors.borderSubtle
                : AppColors.borderHighlight,
          ),
          boxShadow: _isEnabled && !_isPressed ? AppShadows.buttonRaised : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.statusDanger,
                ),
              )
            else ...[
              const TipidoIcon(
                AppAssets.iconLogOut,
                size: TipidoIconSizes.sm,
                color: AppColors.statusDanger,
              ),
              AppSpacing.hXs,
              Text(
                'Log Out',
                style: AppTextStyles.labelButton.copyWith(
                  color: AppColors.statusDanger,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
