import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../budget/models/budget_models.dart';

enum ProfileAvatarPreset {
  sageLeaf,
  forestBasket,
  mintWallet,
  slateSpark,
  warmSun,
  berryHeart;

  String get label {
    switch (this) {
      case ProfileAvatarPreset.sageLeaf:
        return 'Sage';
      case ProfileAvatarPreset.forestBasket:
        return 'Market';
      case ProfileAvatarPreset.mintWallet:
        return 'Saver';
      case ProfileAvatarPreset.slateSpark:
        return 'Minimal';
      case ProfileAvatarPreset.warmSun:
        return 'Warm';
      case ProfileAvatarPreset.berryHeart:
        return 'Blush';
    }
  }

  IconData get icon {
    switch (this) {
      case ProfileAvatarPreset.sageLeaf:
        return Icons.eco_outlined;
      case ProfileAvatarPreset.forestBasket:
        return Icons.shopping_basket_outlined;
      case ProfileAvatarPreset.mintWallet:
        return Icons.account_balance_wallet_outlined;
      case ProfileAvatarPreset.slateSpark:
        return Icons.auto_awesome_outlined;
      case ProfileAvatarPreset.warmSun:
        return Icons.wb_sunny_outlined;
      case ProfileAvatarPreset.berryHeart:
        return Icons.favorite_border_rounded;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ProfileAvatarPreset.sageLeaf:
        return AppColors.accentSoft;
      case ProfileAvatarPreset.forestBasket:
        return const Color(0xFFE0ECE3);
      case ProfileAvatarPreset.mintWallet:
        return const Color(0xFFE3F0EE);
      case ProfileAvatarPreset.slateSpark:
        return const Color(0xFFE7EAEF);
      case ProfileAvatarPreset.warmSun:
        return const Color(0xFFF5EDE0);
      case ProfileAvatarPreset.berryHeart:
        return const Color(0xFFF3E6E8);
    }
  }

  Color get foregroundColor {
    switch (this) {
      case ProfileAvatarPreset.sageLeaf:
      case ProfileAvatarPreset.forestBasket:
      case ProfileAvatarPreset.mintWallet:
        return AppColors.textAccent;
      case ProfileAvatarPreset.slateSpark:
        return AppColors.textPrimary;
      case ProfileAvatarPreset.warmSun:
        return AppColors.statusWarning;
      case ProfileAvatarPreset.berryHeart:
        return AppColors.statusDanger;
    }
  }
}

enum ProfileImageSource {
  initials,
  preset,
  localFile,
  remoteUrl,
}

class ProfileImageSelection {
  const ProfileImageSelection._({
    required this.source,
    this.preset,
    this.localFilePath,
    this.remoteUrl,
    this.fileName,
  });

  const ProfileImageSelection.initials()
      : this._(source: ProfileImageSource.initials);

  const ProfileImageSelection.preset(ProfileAvatarPreset preset)
      : this._(
          source: ProfileImageSource.preset,
          preset: preset,
        );

  const ProfileImageSelection.localFile({
    required String path,
    String? fileName,
  }) : this._(
          source: ProfileImageSource.localFile,
          localFilePath: path,
          fileName: fileName,
        );

  const ProfileImageSelection.remoteUrl({
    required String url,
    String? fileName,
  }) : this._(
          source: ProfileImageSource.remoteUrl,
          remoteUrl: url,
          fileName: fileName,
        );

  final ProfileImageSource source;
  final ProfileAvatarPreset? preset;
  final String? localFilePath;
  final String? remoteUrl;
  final String? fileName;

  bool get hasCustomImage => source != ProfileImageSource.initials;
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.isAuthenticated,
    this.photoSelection = const ProfileImageSelection.initials(),
    this.lastSyncStatus,
  });

  final String? uid;
  final String fullName;
  final String email;
  final bool isAuthenticated;
  final ProfileImageSelection photoSelection;
  final String? lastSyncStatus;

  String get initials {
    final trimmed = fullName.trim();
    if (trimmed.isNotEmpty) {
      final parts = trimmed.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
    }
    final trimmedEmail = email.trim();
    if (trimmedEmail.isNotEmpty) {
      return trimmedEmail[0].toUpperCase();
    }
    return 'TP';
  }

  /// Displays a privacy-masked identifier scoped only to the signed-in owner.
  String get maskedUid {
    final id = uid?.trim();
    if (id == null || id.isEmpty) {
      return 'Local preview session';
    }
    if (id.length <= 6) {
      return '•••$id';
    }
    return '${id.substring(0, 3)}••••${id.substring(id.length - 3)}';
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    ProfileImageSelection? photoSelection,
    String? lastSyncStatus,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      isAuthenticated: isAuthenticated,
      photoSelection: photoSelection ?? this.photoSelection,
      lastSyncStatus: lastSyncStatus ?? this.lastSyncStatus,
    );
  }
}

class AppPreferences {
  const AppPreferences({
    this.defaultBudgetPeriod = BudgetPeriod.monthly,
    this.showSampleDataHints = true,
    this.confirmBeforeDelete = true,
  });

  final BudgetPeriod defaultBudgetPeriod;
  final bool showSampleDataHints;
  final bool confirmBeforeDelete;

  AppPreferences copyWith({
    BudgetPeriod? defaultBudgetPeriod,
    bool? showSampleDataHints,
    bool? confirmBeforeDelete,
  }) {
    return AppPreferences(
      defaultBudgetPeriod: defaultBudgetPeriod ?? this.defaultBudgetPeriod,
      showSampleDataHints: showSampleDataHints ?? this.showSampleDataHints,
      confirmBeforeDelete: confirmBeforeDelete ?? this.confirmBeforeDelete,
    );
  }
}

class ProfileUploadResult {
  const ProfileUploadResult({
    required this.isRemoteUploaded,
    required this.storagePath,
    required this.statusMessage,
    this.remoteUrl,
  });

  final bool isRemoteUploaded;
  final String storagePath;
  final String statusMessage;
  final String? remoteUrl;
}
