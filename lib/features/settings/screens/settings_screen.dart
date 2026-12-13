import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/widgets/logout_button.dart';
import '../../budget/models/budget_models.dart';
import '../../notifications/models/notification_models.dart';
import '../../notifications/state/notification_store.dart';
import '../../notifications/widgets/notification_preferences_sheet.dart';
import '../../profile/state/profile_store.dart';
import '../../profile/widgets/password_management_sheet.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../widgets/settings_preference_row.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.profileStore,
  });

  final ProfileStore? profileStore;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  ProfileStore? _localStore;
  bool _isSigningOut = false;

  @override
  void dispose() {
    _localStore?.dispose();
    super.dispose();
  }

  ProfileStore _resolveProfileStore(BuildContext context) {
    if (widget.profileStore != null) {
      return widget.profileStore!;
    }
    final scoped = ProfileStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localStore ??= ProfileStore();
  }

  void _cycleDefaultBudgetPeriod(ProfileStore store) {
    final current = store.preferences.defaultBudgetPeriod;
    final nextIndex =
        (BudgetPeriod.values.indexOf(current) + 1) % BudgetPeriod.values.length;
    store.updatePreferences(
      store.preferences.copyWith(
        defaultBudgetPeriod: BudgetPeriod.values[nextIndex],
      ),
    );
  }

  int _enabledNotificationCount(NotificationPreferences prefs) {
    var count = 0;
    for (final type in NotificationType.values) {
      if (prefs.isEnabledFor(type)) {
        count++;
      }
    }
    return count;
  }

  Future<void> _openNotificationPreferences(
    NotificationStore notificationStore,
  ) async {
    final updated = await showNotificationPreferencesSheet(
      context,
      currentPreferences: notificationStore.preferences,
    );
    if (updated != null) {
      notificationStore.updatePreferences(updated);
    }
  }

  Future<void> _handleLogout(
    AuthService authService,
    ProfileStore profileStore,
  ) async {
    if (_isSigningOut) {
      return;
    }
    setState(() => _isSigningOut = true);
    final navigator = Navigator.of(context);
    final clearPrivateStores = TipidoApp.capturePrivateStoreCleanup(context);
    try {
      await authService.signOut();
    } catch (_) {
      // Still clear local session and route to login if Firebase is unconfigured.
    }
    profileStore.clearOnSignOut();
    clearPrivateStores();
    if (!mounted) {
      return;
    }
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthServiceScope.of(context);
    final profileStore = _resolveProfileStore(context);
    final notificationStore = NotificationStoreScope.maybeOf(context);
    final canPop = Navigator.of(context).canPop();

    final listenables = <Listenable>[
      profileStore,
      ?notificationStore,
    ];

    return AnimatedBuilder(
      animation: Listenable.merge(listenables),
      builder: (context, _) {
        final profile = profileStore.resolveProfile(authService.currentUser);
        final prefs = profileStore.preferences;
        final enabledNotifCount = notificationStore == null
            ? null
            : _enabledNotificationCount(notificationStore.preferences);

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.settings),
          body: SafeArea(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    HamburgerMenuButton(
                      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    ),
                    if (canPop) ...[
                      AppSpacing.hXs,
                      TipidoIconButton(
                        tooltip: 'Back',
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                    const Expanded(
                      child: Text(
                        'Settings',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
                AppSpacing.vMd,
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  padding: AppSpacing.cardCompactPadding,
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.profile);
                  },
                  child: Row(
                    children: [
                      ProfileAvatar(profile: profile, size: 48),
                      AppSpacing.hSm,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.fullName,
                              style: AppTextStyles.heading3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AppSpacing.vXxs,
                            Text(
                              profile.email,
                              style: AppTextStyles.captionMicro,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.hXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 5,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: AppRadius.full,
                        ),
                        child: Text(
                          'Edit',
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSpacing.vLg,
                const Text('PREFERENCES', style: AppTextStyles.eyebrow),
                AppSpacing.vSm,
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      if (notificationStore != null) ...[
                        SettingsPreferenceRow.chevron(
                          icon: Icons.notifications_active_outlined,
                          title: 'Notification Preferences',
                          subtitle:
                              'Budget, spending, shopping, and price alert toggles',
                          trailingText:
                              '$enabledNotifCount/${NotificationType.values.length} on',
                          onTap: () =>
                              _openNotificationPreferences(notificationStore),
                        ),
                        const Divider(height: 1),
                      ],
                      SettingsPreferenceRow.chevron(
                        icon: Icons.calendar_view_month_outlined,
                        title: 'Default Budget Period',
                        subtitle: 'Tap to switch between Daily, Weekly, Monthly',
                        trailingText: prefs.defaultBudgetPeriod.label,
                        onTap: () => _cycleDefaultBudgetPeriod(profileStore),
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.toggle(
                        icon: Icons.info_outline_rounded,
                        title: 'Sample Data Labels',
                        subtitle: 'Show sample-price hints across preview screens',
                        toggleValue: prefs.showSampleDataHints,
                        onToggleChanged: (value) {
                          profileStore.updatePreferences(
                            prefs.copyWith(showSampleDataHints: value),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.toggle(
                        icon: Icons.shield_outlined,
                        title: 'Confirm Deletions',
                        subtitle: 'Keep undo and safety checks active',
                        toggleValue: prefs.confirmBeforeDelete,
                        onToggleChanged: (value) {
                          profileStore.updatePreferences(
                            prefs.copyWith(confirmBeforeDelete: value),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                AppSpacing.vLg,
                const Text('ACCOUNT & APPLICATION', style: AppTextStyles.eyebrow),
                AppSpacing.vSm,
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      SettingsPreferenceRow.chevron(
                        icon: Icons.person_outline_rounded,
                        title: 'Manage Profile',
                        subtitle: 'Display name, photo, and account details',
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.profile);
                        },
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.lock_outline_rounded,
                        title: 'Password Management',
                        subtitle: 'Update password or send recovery email',
                        onTap: () => showPasswordManagementSheet(
                          context,
                          profile: profile,
                          authService: authService,
                        ),
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy & Data',
                        subtitle: 'How Tipido protects your private account data',
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.privacy);
                        },
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.palette_outlined,
                        title: 'Design System Preview',
                        subtitle: 'Verify Tipido colors, typography, and widgets',
                        onTap: () {
                          Navigator.of(context)
                              .pushNamed(AppRoutes.themePreview);
                        },
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.info_outline_rounded,
                        title: 'About Tipido',
                        subtitle: 'App version, mission, and data transparency',
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.about);
                        },
                      ),
                    ],
                  ),
                ),
                AppSpacing.vLg,
                LogoutButton(
                  isLoading: _isSigningOut,
                  onPressed: () => _handleLogout(authService, profileStore),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
