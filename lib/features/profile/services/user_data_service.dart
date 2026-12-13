import '../../../core/services/firestore_client.dart';
import '../../../core/services/firestore_collections.dart';
import '../../auth/models/auth_user.dart';
import '../models/firestore_user_model.dart';
import '../models/profile_models.dart';

/// Manages private per-user documents under `users/{uid}`.
class UserDataService {
  const UserDataService({
    required this.client,
  });

  final FirestoreClient client;

  bool get isAvailable => client.isAvailable;

  Future<FirestoreUserDocument?> fetchUser(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return null;
    }
    final snapshot = await client.getDocument(
      FirestoreCollections.users,
      cleanUid,
    );
    if (snapshot == null) {
      return null;
    }
    return FirestoreUserDocument.fromFirestoreMap(snapshot.id, snapshot.data);
  }

  /// Creates the user document if it does not exist yet without overwriting
  /// existing profile customizations or creating duplicate documents.
  Future<FirestoreUserDocument?> ensureUserDocument(AuthUser authUser) async {
    final cleanUid = authUser.uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return null;
    }
    final existing = await fetchUser(cleanUid);
    if (existing != null) {
      return existing;
    }

    final now = DateTime.now();
    final created = FirestoreUserDocument(
      uid: cleanUid,
      fullName: authUser.displayLabel,
      email: authUser.email.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await client.setDocument(
      FirestoreCollections.users,
      cleanUid,
      created.toFirestoreMap(),
      merge: true,
    );
    return created;
  }

  Future<void> updateUserProfile({
    required String uid,
    String? fullName,
    String? email,
    String? photoUrl,
    ProfileAvatarPreset? avatarPreset,
    bool clearPhotoUrl = false,
    bool clearAvatarPreset = false,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    final payload = <String, dynamic>{
      'uid': cleanUid,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (fullName != null && fullName.trim().isNotEmpty) {
      payload['fullName'] = fullName.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      payload['email'] = email.trim();
    }
    if (clearPhotoUrl) {
      payload['photoUrl'] = null;
    } else if (photoUrl != null) {
      payload['photoUrl'] = photoUrl;
    }
    if (clearAvatarPreset) {
      payload['avatarPreset'] = null;
    } else if (avatarPreset != null) {
      payload['avatarPreset'] = avatarPreset.name;
    }

    await client.setDocument(
      FirestoreCollections.users,
      cleanUid,
      payload,
      merge: true,
    );
  }

  Future<void> updatePreferences({
    required String uid,
    required AppPreferences preferences,
  }) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.setDocument(
      FirestoreCollections.users,
      cleanUid,
      {
        'uid': cleanUid,
        'defaultBudgetPeriod': preferences.defaultBudgetPeriod.name,
        'showSampleDataHints': preferences.showSampleDataHints,
        'confirmBeforeDelete': preferences.confirmBeforeDelete,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      merge: true,
    );
  }

  Future<void> deleteUserDocument(String uid) async {
    final cleanUid = uid.trim();
    if (cleanUid.isEmpty || !client.isAvailable) {
      return;
    }
    await client.deleteDocument(FirestoreCollections.users, cleanUid);
  }
}
