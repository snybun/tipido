import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_secondary_button.dart';

class DashboardEmptyState extends StatelessWidget {
  const DashboardEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onActionPressed,
    this.icon = Icons.search_off_rounded,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TipidoCard(
      style: TipidoCardStyle.inset,
      padding: AppSpacing.cardPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.bgSurfaceElevated,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: AppColors.textSecondary),
          ),
          AppSpacing.vSm,
          Text(
            title,
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          AppSpacing.vXxs,
          Text(
            message,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onActionPressed != null) ...[
            AppSpacing.vSm,
            TipidoGhostButton(
              label: actionLabel!,
              onPressed: onActionPressed,
            ),
          ],
        ],
      ),
    );
  }
}

class DashboardLoadingView extends StatelessWidget {
  const DashboardLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Expanded(child: _SkeletonBlock(height: 112, radius: AppRadius.card)),
            AppSpacing.hSm,
            Expanded(child: _SkeletonBlock(height: 112, radius: AppRadius.card)),
          ],
        ),
        AppSpacing.vLg,
        const _SkeletonBlock(height: 18, width: 150, radius: AppRadius.small),
        AppSpacing.vSm,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            4,
            (_) => const _SkeletonBlock(
              height: 54,
              width: 62,
              radius: AppRadius.button,
            ),
          ),
        ),
        AppSpacing.vLg,
        const _SkeletonBlock(height: 18, width: 160, radius: AppRadius.small),
        AppSpacing.vSm,
        const _SkeletonBlock(height: 128, radius: AppRadius.card),
        AppSpacing.vLg,
        const _SkeletonBlock(height: 18, width: 170, radius: AppRadius.small),
        AppSpacing.vSm,
        const Row(
          children: [
            Expanded(child: _SkeletonBlock(height: 104, radius: AppRadius.card)),
            AppSpacing.hSm,
            Expanded(child: _SkeletonBlock(height: 104, radius: AppRadius.card)),
          ],
        ),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    required this.radius,
    this.width,
  });

  final double height;
  final double? width;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.bgSurfaceInset,
          borderRadius: radius,
        ),
      ),
    );
  }
}
