import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../features/auth/models/auth_user.dart';
import '../../features/auth/services/auth_service.dart';
import '../../features/profile/state/profile_store.dart';
import '../../features/profile/widgets/profile_avatar.dart';
import '../constants/app_assets.dart';
import '../constants/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'tipido_card.dart';
import 'tipido_icon.dart';
import 'tipido_secondary_button.dart';

class TipidoDrawerItemData {
  const TipidoDrawerItemData({
    required this.label,
    required this.route,
    this.svgAsset,
    this.iconData,
    this.isDestructive = false,
  });

  final String label;
  final String route;
  final String? svgAsset;
  final IconData? iconData;
  final bool isDestructive;
}

class TipidoNavigationDrawer extends StatelessWidget {
  const TipidoNavigationDrawer({
    super.key,
    required this.currentRoute,
    this.onNavigate,
    this.onLogout,
  });

  final String currentRoute;
  final ValueChanged<String>? onNavigate;
  final VoidCallback? onLogout;

  static const List<TipidoDrawerItemData> items = [
    TipidoDrawerItemData(
      label: 'Home',
      route: AppRoutes.home,
      svgAsset: AppAssets.iconHome,
    ),
    TipidoDrawerItemData(
      label: 'Explore',
      route: AppRoutes.explore,
      svgAsset: AppAssets.iconExplore,
    ),
    TipidoDrawerItemData(
      label: 'Compare Prices',
      route: AppRoutes.compare,
      svgAsset: AppAssets.iconCategories,
    ),
    TipidoDrawerItemData(
      label: 'My Budget',
      route: AppRoutes.budget,
      svgAsset: AppAssets.iconBudget,
    ),
    TipidoDrawerItemData(
      label: 'Shopping List',
      route: AppRoutes.shoppingList,
      iconData: Icons.checklist_rounded,
    ),
    TipidoDrawerItemData(
      label: 'Expense Tracker',
      route: AppRoutes.expenses,
      iconData: Icons.receipt_long_outlined,
    ),
    TipidoDrawerItemData(
      label: 'Favorites',
      route: AppRoutes.favorites,
      svgAsset: AppAssets.iconSaved,
    ),
    TipidoDrawerItemData(
      label: 'Notifications',
      route: AppRoutes.notifications,
      svgAsset: AppAssets.iconBell,
    ),
    TipidoDrawerItemData(
      label: 'Profile',
      route: AppRoutes.profile,
      iconData: Icons.person_outline_rounded,
    ),
    TipidoDrawerItemData(
      label: 'Settings',
      route: AppRoutes.settings,
      svgAsset: AppAssets.iconSettings,
    ),
    TipidoDrawerItemData(
      label: 'About',
      route: AppRoutes.about,
      iconData: Icons.info_outline_rounded,
    ),
    TipidoDrawerItemData(
      label: 'Logout',
      route: AppRoutes.login,
      svgAsset: AppAssets.iconLogOut,
      isDestructive: true,
    ),
  ];

  String _initials(AuthUser? user) {
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      final parts = name.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    }
    final email = user?.email.trim();
    if (email != null && email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return 'TS';
  }

  Future<void> _handleDestinationTap(
    BuildContext context,
    TipidoDrawerItemData item,
  ) async {
    final navigator = Navigator.of(context);
    final authService = AuthServiceScope.of(context);
    final clearPrivateStores = TipidoApp.capturePrivateStoreCleanup(context);

    navigator.pop();

    if (item.isDestructive) {
      if (onLogout != null) {
        onLogout!.call();
        return;
      }
      try {
        await authService.signOut();
      } catch (_) {
        // Still route to login if Firebase is not configured yet.
      }
      clearPrivateStores();
      navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
      return;
    }

    if (item.route == currentRoute) {
      return;
    }

    if (onNavigate != null) {
      onNavigate!.call(item.route);
      return;
    }

    if (item.route == AppRoutes.home) {
      navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    } else {
      navigator.pushReplacementNamed(item.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthServiceScope.of(context).currentUser;
    final profileStore = ProfileStoreScope.maybeOf(context);
    final profile = profileStore?.resolveProfile(user);
    final displayName =
        profile?.fullName ?? user?.displayLabel ?? 'Tipido Guest';
    final emailLabel = user?.email ?? 'Sample dashboard mode';

    return Drawer(
      width: 300,
      backgroundColor: AppColors.bgPrimary,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgPrimary,
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(AppRadius.xl),
          ),
          boxShadow: AppShadows.drawerElevation,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  borderRadius: AppRadius.button,
                  onTap: currentRoute == AppRoutes.profile
                      ? null
                      : () {
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          if (onNavigate != null) {
                            onNavigate!.call(AppRoutes.profile);
                          } else {
                            navigator.pushReplacementNamed(AppRoutes.profile);
                          }
                        },
                  child: Row(
                    children: [
                      if (profile != null && profile.photoSelection.hasCustomImage)
                        ProfileAvatar(profile: profile, size: 44)
                      else
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.accentPrimary,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            profile?.initials ?? _initials(user),
                            style: AppTextStyles.labelButton.copyWith(
                              color: AppColors.textOnAccent,
                            ),
                          ),
                        ),
                      AppSpacing.hSm,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              displayName,
                              style: AppTextStyles.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AppSpacing.vXxs,
                            Text(
                              emailLabel,
                              style: AppTextStyles.captionMicro,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.hXs,
                      TipidoIconButton(
                        size: 36,
                        tooltip: 'Close menu',
                        icon: const TipidoIcon(
                          AppAssets.iconClose,
                          size: 18,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                AppSpacing.vMd,
                const Divider(),
                AppSpacing.vSm,
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxs,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, index) {
                      if (index == items.length - 2) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.xs,
                          ),
                          child: Divider(),
                        );
                      }
                      return AppSpacing.vXxs;
                    },
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isActive =
                          !item.isDestructive && item.route == currentRoute;
                      return _DrawerNavTile(
                        item: item,
                        isActive: isActive,
                        onTap: () => _handleDestinationTap(context, item),
                      );
                    },
                  ),
                ),
                AppSpacing.vSm,
                const Text(
                  'Tipido · Smart Price & Budget Assistant',
                  style: AppTextStyles.captionMicro,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final TipidoDrawerItemData item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = item.isDestructive
        ? AppColors.statusDanger
        : isActive
            ? AppColors.textAccent
            : AppColors.textPrimary;

    final iconColor = item.isDestructive
        ? AppColors.statusDanger
        : isActive
            ? AppColors.accentPrimary
            : AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accentSoft : Colors.transparent,
          borderRadius: AppRadius.button,
          boxShadow: isActive ? AppShadows.buttonRaised : null,
        ),
        child: Row(
          children: [
            if (item.svgAsset != null)
              TipidoIcon(
                item.svgAsset!,
                size: 20,
                color: iconColor,
              )
            else if (item.iconData != null)
              Icon(
                item.iconData,
                size: 20,
                color: iconColor,
              ),
            AppSpacing.hSm,
            Expanded(
              child: Text(
                item.label,
                style: (isActive
                        ? AppTextStyles.labelButton
                        : AppTextStyles.bodyMedium)
                    .copyWith(color: foregroundColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
