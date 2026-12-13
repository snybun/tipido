import '../../budget/models/budget_models.dart';
import 'profile_models.dart';

/// Firestore document model stored under `users/{uid}`.
/// Passwords are NEVER included or persisted in Firestore.
class FirestoreUserDocument {
  const FirestoreUserDocument({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
    this.avatarPreset,
    this.defaultBudgetPeriod = BudgetPeriod.monthly,
    this.showSampleDataHints = true,
    this.confirmBeforeDelete = true,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;
  final ProfileAvatarPreset? avatarPreset;
  final BudgetPeriod defaultBudgetPeriod;
  final bool showSampleDataHints;
  final bool confirmBeforeDelete;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfileImageSelection toImageSelection() {
    if (photoUrl != null && photoUrl!.trim().isNotEmpty) {
      return ProfileImageSelection.remoteUrl(url: photoUrl!.trim());
    }
    if (avatarPreset != null) {
      return ProfileImageSelection.preset(avatarPreset!);
    }
    return const ProfileImageSelection.initials();
  }

  AppPreferences toPreferences() {
    return AppPreferences(
      defaultBudgetPeriod: defaultBudgetPeriod,
      showSampleDataHints: showSampleDataHints,
      confirmBeforeDelete: confirmBeforeDelete,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'uid': uid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'photoUrl': photoUrl,
      'avatarPreset': avatarPreset?.name,
      'defaultBudgetPeriod': defaultBudgetPeriod.name,
      'showSampleDataHints': showSampleDataHints,
      'confirmBeforeDelete': confirmBeforeDelete,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static FirestoreUserDocument fromFirestoreMap(
    String docId,
    Map<String, dynamic> map,
  ) {
    final now = DateTime.now();
    return FirestoreUserDocument(
      uid: (map['uid'] as String?)?.trim().isNotEmpty == true
          ? (map['uid'] as String).trim()
          : docId,
      fullName: (map['fullName'] as String? ?? '').trim(),
      email: (map['email'] as String? ?? '').trim(),
      photoUrl: map['photoUrl'] as String?,
      avatarPreset: _parsePreset(map['avatarPreset'] as String?),
      defaultBudgetPeriod: _parsePeriod(map['defaultBudgetPeriod'] as String?),
      showSampleDataHints: map['showSampleDataHints'] as bool? ?? true,
      confirmBeforeDelete: map['confirmBeforeDelete'] as bool? ?? true,
      createdAt: _parseDate(map['createdAt']) ?? now,
      updatedAt: _parseDate(map['updatedAt']) ?? now,
    );
  }

  static ProfileAvatarPreset? _parsePreset(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    for (final preset in ProfileAvatarPreset.values) {
      if (preset.name == raw) {
        return preset;
      }
    }
    return null;
  }

  static BudgetPeriod _parsePeriod(String? raw) {
    for (final period in BudgetPeriod.values) {
      if (period.name == raw) {
        return period;
      }
    }
    return BudgetPeriod.monthly;
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
