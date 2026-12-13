import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class TipidoSecondaryButton extends StatefulWidget {
  const TipidoSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.isFullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool isFullWidth;

  @override
  State<TipidoSecondaryButton> createState() => _TipidoSecondaryButtonState();
}

class _TipidoSecondaryButtonState extends State<TipidoSecondaryButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = !_isEnabled
        ? AppColors.bgPrimary
        : _isPressed
            ? AppColors.bgSurfaceInset
            : AppColors.bgSurface;

    final borderColor = !_isEnabled || _isPressed
        ? AppColors.borderSubtle
        : AppColors.borderHighlight;

    final textColor =
        _isEnabled ? AppColors.textPrimary : AppColors.textDisabled;

    return GestureDetector(
      onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 48,
        width: widget.isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: AppRadius.button,
          border: Border.all(color: borderColor),
          boxShadow: _isEnabled && !_isPressed
              ? const [
                  BoxShadow(
                    color: Color(0x99C4C9D6),
                    offset: Offset(4, 4),
                    blurRadius: 10,
                  ),
                  BoxShadow(
                    color: Color(0xF2FFFFFF),
                    offset: Offset(-4, -4),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize:
              widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.leading != null) ...[
              widget.leading!,
              AppSpacing.hXs,
            ],
            Text(
              widget.label,
              style: AppTextStyles.labelButton.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}

class TipidoGhostButton extends StatefulWidget {
  const TipidoGhostButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;

  @override
  State<TipidoGhostButton> createState() => _TipidoGhostButtonState();
}

class _TipidoGhostButtonState extends State<TipidoGhostButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final textColor =
        _isEnabled ? AppColors.textAccent : AppColors.textDisabled;

    return GestureDetector(
      onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: _isPressed ? AppColors.accentSoft : Colors.transparent,
          borderRadius: AppRadius.button,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.leading != null) ...[
              widget.leading!,
              AppSpacing.hXs,
            ],
            Text(
              widget.label,
              style: AppTextStyles.labelButton.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}

class TipidoIconButton extends StatefulWidget {
  const TipidoIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 44,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;

  @override
  State<TipidoIconButton> createState() => _TipidoIconButtonState();
}

class _TipidoIconButtonState extends State<TipidoIconButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: _isEnabled ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: _isEnabled ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _isPressed ? AppColors.bgSurfaceInset : AppColors.bgSurface,
          borderRadius: AppRadius.iconButton,
          border: Border.all(
            color: _isPressed
                ? AppColors.borderSubtle
                : AppColors.borderHighlight,
          ),
          boxShadow: _isEnabled && !_isPressed
              ? const [
                  BoxShadow(
                    color: Color(0x99C4C9D6),
                    offset: Offset(4, 4),
                    blurRadius: 10,
                  ),
                  BoxShadow(
                    color: Color(0xF2FFFFFF),
                    offset: Offset(-4, -4),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: widget.icon,
      ),
    );

    if (widget.tooltip == null) {
      return button;
    }

    return Tooltip(
      message: widget.tooltip!,
      child: button,
    );
  }
}
