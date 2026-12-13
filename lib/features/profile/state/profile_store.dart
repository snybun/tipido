import 'package:material_ui/material_ui.dart';

import '../../auth/models/auth_user.dart';
import '../models/profile_models.dart';

/// Holds per-account profile edits and application preferences.
/// Account-specific overrides are keyed by [uid] and cleared on sign-out so
/// private user data is never exposed to another account.
class ProfileStore extends ChangeNotifier {
  ProfileStore({
    AppPreferences? initialPreferences,
  }) : _preferences = initialPreferences ?? const AppPreferences();

  static const String _guestKey = '__guest__';

  final Map<String, String> _fullNameOverrides = {};
  final Map<String, ProfileImageSelection> _photoOverrides = {};
  final Map<String, String> _syncStatusByAccount = {};
  AppPreferences _preferences;

  AppPreferences get preferences => _preferences;

  String _accountKey(String? uid) =>
      (uid != null && uid.trim().isNotEmpty) ? uid.trim() : _guestKey;

  UserProfile resolveProfile(AuthUser? authUser) {
    final key = _accountKey(authUser?.uid);
    final defaultName = authUser?.displayName?.trim();
    final fallbackName = (defaultName != null && defaultName.isNotEmpty)
        ? defaultName
        : (authUser != null ? authUser.displayLabel : 'Tipido Guest');

    return UserProfile(
      uid: authUser?.uid,
      fullName: _fullNameOverrides[key] ?? fallbackName,
      email: authUser?.email ?? 'Sign in to sync your account',
      isAuthenticated: authUser != null,
      photoSelection:
          _photoOverrides[key] ?? const ProfileImageSelection.initials(),
      lastSyncStatus: _syncStatusByAccount[key],
    );
  }

  void updateFullName({
    required String? uid,
    required String fullName,
    String? syncStatus,
  }) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final key = _accountKey(uid);
    _fullNameOverrides[key] = trimmed;
    if (syncStatus != null) {
      _syncStatusByAccount[key] = syncStatus;
    }
    notifyListeners();
  }

  void updatePhotoSelection({
    required String? uid,
    required ProfileImageSelection selection,
    String? syncStatus,
  }) {
    final key = _accountKey(uid);
    _photoOverrides[key] = selection;
    if (syncStatus != null) {
      _syncStatusByAccount[key] = syncStatus;
    }
    notifyListeners();
  }

  void updatePreferences(AppPreferences updated) {
    _preferences = updated;
    notifyListeners();
  }

  /// Clears all account-scoped private overrides when signing out so the next
  /// user cannot see any cached details from a previous session.
  void clearOnSignOut() {
    _fullNameOverrides.clear();
    _photoOverrides.clear();
    _syncStatusByAccount.clear();
    notifyListeners();
  }
}

class ProfileStoreScope extends InheritedNotifier<ProfileStore> {
  const ProfileStoreScope({
    super.key,
    required ProfileStore store,
    required super.child,
  }) : super(notifier: store);

  static ProfileStore? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<ProfileStoreScope>()
        ?.notifier;
  }

  static ProfileStore of(BuildContext context) {
    final store = maybeOf(context);
    assert(store != null, 'No ProfileStoreScope found in widget tree.');
    return store!;
  }
}
