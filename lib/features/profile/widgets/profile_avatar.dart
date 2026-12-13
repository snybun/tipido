import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/profile_models.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    this.size = 64,
    this.showEditBadge = false,
    this.onTap,
  });

  final UserProfile profile;
  final double size;
  final bool showEditBadge;
  final VoidCallback? onTap;

  Widget _buildInitials() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.borderHighlight, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        profile.initials,
        style: AppTextStyles.heading3.copyWith(
          color: AppColors.textAccent,
          fontSize: size * 0.34,
        ),
      ),
    );
  }

  Widget _buildContent() {
    final selection = profile.photoSelection;

    switch (selection.source) {
      case ProfileImageSource.initials:
        return _buildInitials();
      case ProfileImageSource.preset:
        final preset = selection.preset ?? ProfileAvatarPreset.sageLeaf;
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: preset.backgroundColor,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderHighlight, width: 2),
          ),
          alignment: Alignment.center,
          child: Icon(
            preset.icon,
            size: size * 0.44,
            color: preset.foregroundColor,
          ),
        );
      case ProfileImageSource.localFile:
        final path = selection.localFilePath;
        if (path != null && File(path).existsSync()) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderHighlight, width: 2),
            ),
            child: ClipOval(
              child: Image.file(
                File(path),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildInitials(),
              ),
            ),
          );
        }
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.accentPrimary, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.photo_camera_back_outlined,
            size: size * 0.42,
            color: AppColors.textAccent,
          ),
        );
      case ProfileImageSource.remoteUrl:
        final url = selection.remoteUrl;
        if (url != null && url.isNotEmpty) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderHighlight, width: 2),
            ),
            child: ClipOval(
              child: Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildInitials(),
              ),
            ),
          );
        }
        return _buildInitials();
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        _buildContent(),
        if (showEditBadge)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.accentPrimary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.bgSurface, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 12,
                color: AppColors.textOnAccent,
              ),
            ),
          ),
      ],
    );

    if (onTap == null) {
      return avatar;
    }

    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: 'Change profile picture',
        child: avatar,
      ),
    );
  }
}
