import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../core/services/firebase_setup.dart';
import '../../../core/services/firestore_client.dart';
import '../models/profile_models.dart';
import 'user_data_service.dart';

/// Service contract for syncing private user profile details to Cloud
/// Firestore and profile pictures to Firebase Storage.
abstract class ProfileStorageService {
  bool get isCloudConfigured;

  String userDocumentPath(String uid);

  String profileImageStoragePath({
    required String uid,
    required String extension,
  });

  String? validateImageFile(String filePath);

  Future<ProfileUploadResult> uploadProfileImage({
    required String? uid,
    required ProfileImageSelection selection,
  });

  Future<String> syncUserDetails({
    required String? uid,
    required String fullName,
  });
}

class FirebaseProfileStorageService implements ProfileStorageService {
  const FirebaseProfileStorageService({
    this.userDataService,
    this.storage,
  });

  final UserDataService? userDataService;
  final FirebaseStorage? storage;

  static const int maxImageBytes = 5 * 1024 * 1024;
  static const List<String> allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  @override
  bool get isCloudConfigured =>
      storage != null || FirebaseSetup.isStorageAvailable;

  @override
  String userDocumentPath(String uid) => 'users/${uid.trim()}';

  @override
  String profileImageStoragePath({
    required String uid,
    required String extension,
  }) {
    final cleanExt = extension.toLowerCase().replaceFirst('.', '');
    final safeExt = allowedExtensions.contains(cleanExt) ? cleanExt : 'jpg';
    return 'users/${uid.trim()}/profile/avatar.$safeExt';
  }

  static String contentTypeForExtension(String extension) {
    switch (extension.toLowerCase().replaceFirst('.', '')) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  @override
  String? validateImageFile(String filePath) {
    final trimmed = filePath.trim();
    if (trimmed.isEmpty) {
      return 'Select a valid image file.';
    }
    final dotIndex = trimmed.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == trimmed.length - 1) {
      return 'Image must use JPG, PNG, or WEBP format.';
    }
    final ext = trimmed.substring(dotIndex + 1).toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      return 'Unsupported image format. Use JPG, PNG, or WEBP.';
    }
    final file = File(trimmed);
    if (file.existsSync() && file.lengthSync() > maxImageBytes) {
      return 'Profile image must be 5 MB or smaller.';
    }
    return null;
  }

  @override
  Future<ProfileUploadResult> uploadProfileImage({
    required String? uid,
    required ProfileImageSelection selection,
  }) async {
    final cleanUid = uid?.trim() ?? '';
    final safeUid = cleanUid.isNotEmpty ? cleanUid : 'guest';

    if (selection.source == ProfileImageSource.localFile) {
      final path = selection.localFilePath ?? '';
      final validationError = validateImageFile(path);
      if (validationError != null) {
        throw FormatException(validationError);
      }
      final ext = path.substring(path.lastIndexOf('.') + 1);
      final targetPath = profileImageStoragePath(uid: safeUid, extension: ext);

      if (!isCloudConfigured || cleanUid.isEmpty) {
        return ProfileUploadResult(
          isRemoteUploaded: false,
          storagePath: targetPath,
          statusMessage:
              'Picture saved locally. Firebase Storage upload ($targetPath) will connect once Firebase is configured.',
        );
      }

      final file = File(path);
      if (!file.existsSync()) {
        return ProfileUploadResult(
          isRemoteUploaded: false,
          storagePath: targetPath,
          statusMessage:
              'Image path saved locally. Select an existing image file on device to upload to $targetPath.',
        );
      }

      try {
        final firebaseStorage = storage ?? FirebaseStorage.instance;
        final ref = firebaseStorage.ref().child(targetPath);
        await ref.putFile(
          file,
          SettableMetadata(contentType: contentTypeForExtension(ext)),
        );
        final downloadUrl = await ref.getDownloadURL();
        final dataService = userDataService;
        if (dataService != null && dataService.isAvailable) {
          await dataService.updateUserProfile(
            uid: cleanUid,
            photoUrl: downloadUrl,
            clearAvatarPreset: true,
          );
        }
        return ProfileUploadResult(
          isRemoteUploaded: true,
          storagePath: targetPath,
          remoteUrl: downloadUrl,
          statusMessage: 'Profile picture uploaded to Firebase Storage.',
        );
      } on FirebaseException catch (error) {
        return ProfileUploadResult(
          isRemoteUploaded: false,
          storagePath: targetPath,
          statusMessage:
              'Saved locally (Firebase Storage error: ${error.code}).',
        );
      }
    }

    final docPath = userDocumentPath(safeUid);
    final dataService = userDataService;
    if (cleanUid.isNotEmpty &&
        dataService != null &&
        dataService.isAvailable) {
      try {
        await dataService.updateUserProfile(
          uid: cleanUid,
          avatarPreset: selection.preset,
          clearPhotoUrl: true,
          clearAvatarPreset: selection.source == ProfileImageSource.initials,
        );
        return ProfileUploadResult(
          isRemoteUploaded: true,
          storagePath: docPath,
          statusMessage: 'Avatar preference synced to Cloud Firestore.',
        );
      } on FirestoreFailure catch (error) {
        return ProfileUploadResult(
          isRemoteUploaded: false,
          storagePath: docPath,
          statusMessage: 'Saved locally (${error.message}).',
        );
      }
    }

    return ProfileUploadResult(
      isRemoteUploaded: false,
      storagePath: docPath,
      statusMessage:
          'Avatar preference saved locally. Firestore sync ($docPath) will connect during Firebase setup.',
    );
  }

  @override
  Future<String> syncUserDetails({
    required String? uid,
    required String fullName,
  }) async {
    final cleanUid = uid?.trim() ?? '';
    final trimmed = fullName.trim();
    if (cleanUid.isEmpty || trimmed.isEmpty) {
      return 'Updated locally.';
    }

    var syncedAuth = false;
    var syncedFirestore = false;

    if (FirebaseSetup.isAuthAvailable) {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null && firebaseUser.uid == cleanUid) {
        await firebaseUser.updateDisplayName(trimmed);
        syncedAuth = true;
      }
    }

    final dataService = userDataService;
    if (dataService != null && dataService.isAvailable) {
      try {
        await dataService.updateUserProfile(
          uid: cleanUid,
          fullName: trimmed,
        );
        syncedFirestore = true;
      } on FirestoreFailure catch (error) {
        return 'Updated locally (${error.message}).';
      }
    }

    if (syncedFirestore) {
      return 'Synced account profile to Cloud Firestore (${userDocumentPath(cleanUid)}).';
    }
    if (syncedAuth) {
      return 'Updated Firebase Authentication display name.';
    }
    return 'Updated locally. Firestore profile sync will activate once Firebase is configured.';
  }
}
