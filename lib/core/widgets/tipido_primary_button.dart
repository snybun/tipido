import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class TipidoPrimaryButton extends StatefulWidget {
  const TipidoPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.isFullWidth = true,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool isFullWidth;
  final bool isLoading;

  @override
  State<TipidoPrimaryButton> createState() => _TipidoPrimaryButtonState();
}

class _TipidoPrimaryButtonState extends State<TipidoPrimaryButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = !_isEnabled
        ? AppColors.accentDisabled
        : _isPressed
            ? AppColors.accentPressed
            : AppColors.accentPrimary;

    return GestureDetector(
      onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: _isEnabled ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 48,
        width: widget.isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.button,
          boxShadow: _isEnabled && !_isPressed
              ? const [
                  BoxShadow(
                    color: AppColors.accentShadowDark,
                    offset: Offset(4, 6),
                    blurRadius: 14,
                  ),
                  BoxShadow(
                    color: AppColors.accentShadowLight,
                    offset: Offset(-3, -3),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize:
              widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.isLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textOnAccent,
                ),
              )
            else ...[
              if (widget.leading != null) ...[
                widget.leading!,
                AppSpacing.hXs,
              ],
              Text(
                widget.label,
                style: AppTextStyles.labelButton.copyWith(
                  color: AppColors.textOnAccent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
