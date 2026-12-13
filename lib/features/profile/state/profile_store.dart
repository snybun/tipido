import 'package:material_ui/material_ui.dart';

import '../../../core/services/firestore_client.dart';
import '../../auth/models/auth_user.dart';
import '../models/firestore_user_model.dart';
import '../models/profile_models.dart';
import '../services/user_data_service.dart';

/// Holds per-account profile edits and application preferences.
/// Account-specific overrides are keyed by [uid] and cleared on sign-out so
/// private user data is never exposed to another account.
class ProfileStore extends ChangeNotifier {
  ProfileStore({
    AppPreferences? initialPreferences,
    UserDataService? userDataService,
  })  : _preferences = initialPreferences ?? const AppPreferences(),
        _userDataService = userDataService;

  static const String _guestKey = '__guest__';

  final UserDataService? _userDataService;
  final Map<String, String> _fullNameOverrides = {};
  final Map<String, ProfileImageSelection> _photoOverrides = {};
  final Map<String, String> _syncStatusByAccount = {};
  AppPreferences _preferences;
  bool _isLoading = false;
  String? _errorMessage;

  AppPreferences get preferences => _preferences;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> syncFromCloud(AuthUser user) async {
    final service = _userDataService;
    if (service == null || !service.isAvailable) {
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final doc = await service.ensureUserDocument(user);
      if (doc != null) {
        applyRemoteDocument(doc);
      }
    } on FirestoreFailure catch (error) {
      _errorMessage = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void applyRemoteDocument(FirestoreUserDocument doc) {
    final key = _accountKey(doc.uid);
    if (doc.fullName.isNotEmpty) {
      _fullNameOverrides[key] = doc.fullName;
    }
    _photoOverrides[key] = doc.toImageSelection();
    _preferences = doc.toPreferences();
    _syncStatusByAccount[key] = 'Synced with Cloud Firestore (users/${doc.uid}).';
  }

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

  void updatePreferences(AppPreferences updated, {String? uid}) {
    _preferences = updated;
    notifyListeners();
    final service = _userDataService;
    if (service != null && service.isAvailable && uid != null && uid.isNotEmpty) {
      service.updatePreferences(uid: uid, preferences: updated).catchError((_) {});
    }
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
