import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

enum TipidoCardStyle {
  raised,
  elevated,
  inset,
  accentTint,
}

class TipidoCardDecoration {
  TipidoCardDecoration._();

  static BoxDecoration forStyle(
    TipidoCardStyle style, {
    BorderRadius borderRadius = AppRadius.card,
  }) {
    switch (style) {
      case TipidoCardStyle.raised:
        return BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: borderRadius,
          border: Border.all(color: AppColors.borderHighlight),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowDark,
              offset: Offset(6, 6),
              blurRadius: 16,
            ),
            BoxShadow(
              color: AppColors.shadowLight,
              offset: Offset(-6, -6),
              blurRadius: 14,
            ),
          ],
        );
      case TipidoCardStyle.elevated:
        return BoxDecoration(
          color: AppColors.bgSurfaceElevated,
          borderRadius: borderRadius,
          border: Border.all(color: AppColors.borderSubtle),
        );
      case TipidoCardStyle.inset:
        return BoxDecoration(
          color: AppColors.bgSurfaceInset,
          borderRadius: borderRadius,
          border: Border.all(color: AppColors.borderSubtle),
        );
      case TipidoCardStyle.accentTint:
        return BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: borderRadius,
          border: Border.all(color: AppColors.accentPrimary),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowDark,
              offset: Offset(6, 6),
              blurRadius: 16,
            ),
            BoxShadow(
              color: AppColors.shadowLight,
              offset: Offset(-6, -6),
              blurRadius: 14,
            ),
          ],
        );
    }
  }
}

class TipidoCard extends StatelessWidget {
  const TipidoCard({
    super.key,
    required this.child,
    this.style = TipidoCardStyle.raised,
    this.padding = AppSpacing.cardPadding,
    this.borderRadius = AppRadius.card,
    this.onTap,
  });

  final Widget child;
  final TipidoCardStyle style;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final container = Container(
      decoration: TipidoCardDecoration.forStyle(
        style,
        borderRadius: borderRadius,
      ),
      padding: padding,
      child: child,
    );

    if (onTap == null) {
      return container;
    }

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: container,
      ),
    );
  }
}
