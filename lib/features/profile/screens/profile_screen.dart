import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/services/firebase_setup.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/hamburger_menu_button.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_icon.dart';
import '../../../core/widgets/tipido_navigation_drawer.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../auth/services/auth_service.dart';
import '../../settings/widgets/settings_preference_row.dart';
import '../models/profile_models.dart';
import '../services/profile_storage_service.dart';
import '../state/profile_store.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/password_management_sheet.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_image_picker_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.profileStore,
    this.storageService = const FirebaseProfileStorageService(),
  });

  final ProfileStore? profileStore;
  final ProfileStorageService storageService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  ProfileStore? _localStore;

  @override
  void dispose() {
    _localStore?.dispose();
    super.dispose();
  }

  ProfileStore _resolveStore(BuildContext context) {
    if (widget.profileStore != null) {
      return widget.profileStore!;
    }
    final scoped = ProfileStoreScope.maybeOf(context);
    if (scoped != null) {
      return scoped;
    }
    return _localStore ??= ProfileStore();
  }

  Future<void> _openEditProfile(
    ProfileStore profileStore,
    UserProfile profile,
  ) async {
    final updatedName = await showEditProfileSheet(
      context,
      profile: profile,
    );
    if (updatedName == null || !mounted) {
      return;
    }
    final syncStatus = await widget.storageService.syncUserDetails(
      uid: profile.uid,
      fullName: updatedName,
    );
    if (!mounted) {
      return;
    }
    profileStore.updateFullName(
      uid: profile.uid,
      fullName: updatedName,
      syncStatus: syncStatus,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Updated display name to $updatedName')),
      );
  }

  Future<void> _openImagePicker(
    ProfileStore profileStore,
    UserProfile profile,
  ) async {
    final selected = await showProfileImagePickerSheet(
      context,
      currentSelection: profile.photoSelection,
    );
    if (selected == null || !mounted) {
      return;
    }
    try {
      final result = await widget.storageService.uploadProfileImage(
        uid: profile.uid,
        selection: selected,
      );
      if (!mounted) {
        return;
      }
      profileStore.updatePhotoSelection(
        uid: profile.uid,
        selection: selected,
        syncStatus: result.statusMessage,
      );
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(result.statusMessage)));
    } on FormatException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthServiceScope.of(context);
    final profileStore = _resolveStore(context);
    final canPop = Navigator.of(context).canPop();

    return AnimatedBuilder(
      animation: profileStore,
      builder: (context, _) {
        final profile = profileStore.resolveProfile(authService.currentUser);
        final statusText = profile.isAuthenticated
            ? (FirebaseSetup.isInitialized
                ? 'Signed in with Firebase'
                : 'Signed in')
            : 'Guest preview (not signed in)';

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.bgPrimary,
          drawer: const TipidoNavigationDrawer(currentRoute: AppRoutes.profile),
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
                        'Profile',
                        style: AppTextStyles.heading3,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TipidoIconButton(
                      tooltip: 'Open settings',
                      icon: const TipidoIcon(
                        AppAssets.iconSettings,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.settings);
                      },
                    ),
                  ],
                ),
                AppSpacing.vMd,
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  child: Column(
                    children: [
                      ProfileAvatar(
                        profile: profile,
                        size: 76,
                        showEditBadge: true,
                        onTap: () => _openImagePicker(profileStore, profile),
                      ),
                      AppSpacing.vXxs,
                      GestureDetector(
                        onTap: () => _openImagePicker(profileStore, profile),
                        child: Text(
                          'Change photo',
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
                      ),
                      AppSpacing.vSm,
                      Text(
                        profile.fullName,
                        style: AppTextStyles.heading2,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppSpacing.vXxs,
                      Text(
                        profile.email,
                        style: AppTextStyles.bodySmall,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      AppSpacing.vXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: AppRadius.full,
                        ),
                        child: Text(
                          statusText,
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
                      ),
                      AppSpacing.vMd,
                      TipidoSecondaryButton(
                        label: 'Edit Profile',
                        onPressed: () => _openEditProfile(profileStore, profile),
                      ),
                    ],
                  ),
                ),
                AppSpacing.vMd,
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  padding: AppSpacing.cardCompactPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ACCOUNT INFORMATION',
                        style: AppTextStyles.eyebrow,
                      ),
                      AppSpacing.vSm,
                      _AccountInfoRow(
                        label: 'Display Name',
                        value: profile.fullName,
                      ),
                      const Divider(height: 16),
                      _AccountInfoRow(
                        label: 'Email Address',
                        value: profile.email,
                      ),
                      const Divider(height: 16),
                      _AccountInfoRow(
                        label: 'Account ID',
                        value: profile.maskedUid,
                      ),
                      const Divider(height: 16),
                      _AccountInfoRow(
                        label: 'Cloud Sync',
                        value: FirebaseSetup.isInitialized
                            ? 'Firebase connected'
                            : 'Pending Firebase setup',
                      ),
                      if (profile.lastSyncStatus != null) ...[
                        AppSpacing.vSm,
                        Text(
                          profile.lastSyncStatus!,
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                AppSpacing.vMd,
                TipidoCard(
                  style: TipidoCardStyle.raised,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          'SECURITY & MANAGEMENT',
                          style: AppTextStyles.eyebrow,
                        ),
                      ),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.lock_outline_rounded,
                        title: 'Password Management',
                        subtitle: 'Update password or send reset link',
                        onTap: () => showPasswordManagementSheet(
                          context,
                          profile: profile,
                          authService: authService,
                        ),
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.settings_outlined,
                        title: 'App & Account Settings',
                        subtitle: 'Notifications, preferences, and logout',
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.settings);
                        },
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.privacy_tip_outlined,
                        title: 'Privacy & Data',
                        subtitle: 'Account isolation and data security details',
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.privacy);
                        },
                      ),
                      const Divider(height: 1),
                      SettingsPreferenceRow.chevron(
                        icon: Icons.info_outline_rounded,
                        title: 'About Tipido',
                        subtitle: 'Version info and app overview',
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.about);
                        },
                      ),
                    ],
                  ),
                ),
                AppSpacing.vMd,
                const Text(
                  'Profile details, photos, and settings stay private to your Tipido account.',
                  style: AppTextStyles.captionMicro,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.captionMicro,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        AppSpacing.hSm,
        Flexible(
          child: Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: AppFontWeights.medium,
            ),
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
