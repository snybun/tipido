import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../features/auth/models/auth_user.dart';
import '../../features/auth/services/auth_service.dart';
import 'firebase_setup.dart';
import 'firestore_client.dart';

/// Coordinates authenticated Firebase UID binding, loading states, and error
/// handling across Tipido's data services without embedding Firebase logic
/// inside UI widgets.
class TipidoFirebaseSyncCoordinator extends ChangeNotifier {
  TipidoFirebaseSyncCoordinator({
    required this.firestoreClient,
  });

  final FirestoreClient firestoreClient;

  StreamSubscription<AuthUser?>? _authSubscription;
  String? _activeUid;
  bool _isSyncing = false;
  String? _lastError;

  String? get activeUid => _activeUid;
  bool get isSyncing => _isSyncing;
  String? get lastError => _lastError;
  bool get isCloudConnected =>
      firestoreClient.isAvailable &&
      _activeUid != null &&
      _activeUid!.isNotEmpty;

  void clearError() {
    if (_lastError == null) {
      return;
    }
    _lastError = null;
    notifyListeners();
  }

  void attachAuthService(AuthService authService) {
    _authSubscription?.cancel();
    _authSubscription = null;

    if (authService is FirebaseAuthService && FirebaseSetup.isAuthAvailable) {
      _authSubscription = authService.watchAuthState().listen(
        (user) {
          syncForUser(user);
        },
      );
    }

    final existing = authService.currentUser;
    if (existing != null) {
      syncForUser(existing);
    }
  }

  Future<void> syncForUser(
    AuthUser? user, {
    Future<void> Function(AuthUser user)? onSignedInSync,
    VoidCallback? onSignedOutCleanup,
  }) async {
    if (user == null || user.uid.trim().isEmpty) {
      _activeUid = null;
      _isSyncing = false;
      _lastError = null;
      onSignedOutCleanup?.call();
      notifyListeners();
      return;
    }

    final uid = user.uid.trim();
    if (_activeUid == uid && _isSyncing) {
      return;
    }

    _activeUid = uid;
    _lastError = null;

    if (!firestoreClient.isAvailable || onSignedInSync == null) {
      notifyListeners();
      return;
    }

    _isSyncing = true;
    notifyListeners();

    try {
      await onSignedInSync(user);
    } on FirestoreFailure catch (error) {
      _lastError = error.message;
    } catch (error) {
      _lastError = 'Failed to sync cloud data: $error';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
