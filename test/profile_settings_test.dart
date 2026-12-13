import 'package:flutter_test/flutter_test.dart';
import 'package:tipido/features/auth/models/auth_user.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/profile/models/profile_models.dart';
import 'package:tipido/features/profile/services/profile_storage_service.dart';
import 'package:tipido/features/profile/state/profile_store.dart';

void main() {
  group('ProfileStore account isolation and preferences', () {
    test('isolates private profile edits per user UID and clears on sign-out',
        () {
      final store = ProfileStore();
      const userA = AuthUser(
        uid: 'uid-alice-123',
        email: 'alice@example.com',
        displayName: 'Alice Cruz',
      );
      const userB = AuthUser(
        uid: 'uid-bob-456',
        email: 'bob@example.com',
        displayName: 'Bob Santos',
      );

      store.updateFullName(uid: userA.uid, fullName: 'Alice Marie Cruz');
      store.updatePhotoSelection(
        uid: userA.uid,
        selection: const ProfileImageSelection.preset(
          ProfileAvatarPreset.mintWallet,
        ),
      );

      final profileA = store.resolveProfile(userA);
      expect(profileA.fullName, 'Alice Marie Cruz');
      expect(profileA.email, 'alice@example.com');
      expect(profileA.initials, 'AC');
      expect(profileA.maskedUid, 'uid••••123');
      expect(profileA.photoSelection.preset, ProfileAvatarPreset.mintWallet);

      // User B must never see User A's private edits or photo!
      final profileB = store.resolveProfile(userB);
      expect(profileB.fullName, 'Bob Santos');
      expect(profileB.email, 'bob@example.com');
      expect(profileB.photoSelection.source, ProfileImageSource.initials);

      // Sign out clears cached account overrides cleanly.
      store.clearOnSignOut();
      final resetA = store.resolveProfile(userA);
      expect(resetA.fullName, 'Alice Cruz');
      expect(resetA.photoSelection.source, ProfileImageSource.initials);
    });

    test('updates application preferences cleanly', () {
      final store = ProfileStore();
      expect(store.preferences.defaultBudgetPeriod, BudgetPeriod.monthly);

      store.updatePreferences(
        store.preferences.copyWith(
          defaultBudgetPeriod: BudgetPeriod.weekly,
          showSampleDataHints: false,
        ),
      );

      expect(store.preferences.defaultBudgetPeriod, BudgetPeriod.weekly);
      expect(store.preferences.showSampleDataHints, isFalse);
      expect(store.preferences.confirmBeforeDelete, isTrue);
    });
  });

  group('FirebaseProfileStorageService', () {
    const service = FirebaseProfileStorageService();

    test('builds per-user private Firestore and Storage paths and validates images',
        () {
      expect(service.userDocumentPath('uid-99'), 'users/uid-99');
      expect(
        service.profileImageStoragePath(uid: 'uid-99', extension: '.PNG'),
        'users/uid-99/profile/avatar.png',
      );
      expect(service.validateImageFile(''), isNotNull);
      expect(service.validateImageFile('/tmp/doc.pdf'), isNotNull);
      expect(service.validateImageFile('/tmp/avatar.jpg'), isNull);
      expect(service.validateImageFile('/tmp/avatar.webp'), isNull);
    });

    test('reports honest local status when Firebase Storage is not configured',
        () async {
      expect(service.isCloudConfigured, isFalse);

      final result = await service.uploadProfileImage(
        uid: 'uid-99',
        selection: const ProfileImageSelection.localFile(
          path: '/tmp/avatar.png',
          fileName: 'avatar.png',
        ),
      );
      expect(result.isRemoteUploaded, isFalse);
      expect(result.storagePath, 'users/uid-99/profile/avatar.png');
      expect(result.statusMessage, contains('saved locally'));

      final syncMsg = await service.syncUserDetails(
        uid: 'uid-99',
        fullName: 'Alex Rivera',
      );
      expect(syncMsg, contains('Firestore'));
    });
  });
}
