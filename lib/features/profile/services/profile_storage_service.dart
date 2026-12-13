import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/services/firebase_setup.dart';
import '../models/profile_models.dart';

/// Prepared service contract for syncing private user profile details to
/// Cloud Firestore and profile pictures to Firebase Storage.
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
  const FirebaseProfileStorageService();

  static const int maxImageBytes = 5 * 1024 * 1024;
  static const List<String> allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  @override
  bool get isCloudConfigured => FirebaseSetup.isInitialized;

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
    final safeUid = (uid != null && uid.trim().isNotEmpty) ? uid.trim() : 'guest';

    if (selection.source == ProfileImageSource.localFile) {
      final path = selection.localFilePath ?? '';
      final validationError = validateImageFile(path);
      if (validationError != null) {
        throw FormatException(validationError);
      }
      final ext = path.substring(path.lastIndexOf('.') + 1);
      final targetPath = profileImageStoragePath(uid: safeUid, extension: ext);

      if (!isCloudConfigured || uid == null || uid.trim().isEmpty) {
        return ProfileUploadResult(
          isRemoteUploaded: false,
          storagePath: targetPath,
          statusMessage:
              'Picture saved locally. Firebase Storage upload ($targetPath) will connect once Firebase is configured.',
        );
      }

      // Firebase Storage SDK upload will be connected in Phase 12 (firebase branch).
      return ProfileUploadResult(
        isRemoteUploaded: false,
        storagePath: targetPath,
        statusMessage:
            'Prepared for Firebase Storage upload at $targetPath (connect Firebase Storage in Phase 12).',
      );
    }

    final docPath = userDocumentPath(safeUid);
    if (!isCloudConfigured || uid == null || uid.trim().isEmpty) {
      return ProfileUploadResult(
        isRemoteUploaded: false,
        storagePath: docPath,
        statusMessage:
            'Avatar preference saved locally. Firestore sync ($docPath) will connect during Firebase setup.',
      );
    }

    return ProfileUploadResult(
      isRemoteUploaded: false,
      storagePath: docPath,
      statusMessage: 'Avatar updated locally; Firestore sync ready at $docPath.',
    );
  }

  @override
  Future<String> syncUserDetails({
    required String? uid,
    required String fullName,
  }) async {
    final trimmed = fullName.trim();
    if (isCloudConfigured && uid != null && uid.trim().isNotEmpty) {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null && firebaseUser.uid == uid && trimmed.isNotEmpty) {
        await firebaseUser.updateDisplayName(trimmed);
      }
      return 'Updated account profile (${userDocumentPath(uid)} Firestore sync ready in Phase 12).';
    }
    return 'Updated locally. Firestore profile sync will activate once Firebase is configured.';
  }
}
