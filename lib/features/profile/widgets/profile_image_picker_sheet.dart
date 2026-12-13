import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../models/profile_models.dart';

Future<ProfileImageSelection?> showProfileImagePickerSheet(
  BuildContext context, {
  required ProfileImageSelection currentSelection,
}) {
  return showModalBottomSheet<ProfileImageSelection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (context) => _ProfileImagePickerContent(
      currentSelection: currentSelection,
    ),
  );
}

class _ProfileImagePickerContent extends StatefulWidget {
  const _ProfileImagePickerContent({required this.currentSelection});

  final ProfileImageSelection currentSelection;

  @override
  State<_ProfileImagePickerContent> createState() =>
      _ProfileImagePickerContentState();
}

class _ProfileImagePickerContentState
    extends State<_ProfileImagePickerContent> {
  static const _supportedExtensions = ['.png', '.jpg', '.jpeg', '.webp'];

  late ProfileImageSelection _draft;
  late final TextEditingController _pathController;
  String? _pathError;

  @override
  void initState() {
    super.initState();
    _draft = widget.currentSelection;
    _pathController = TextEditingController(
      text: widget.currentSelection.localFilePath ?? '',
    );
  }

  @override
  void dispose() {
    _pathController.dispose();
    super.dispose();
  }

  void _applyLocalFilePath() {
    final raw = _pathController.text.trim();
    if (raw.isEmpty) {
      setState(() => _pathError = 'Enter an image file path (.jpg, .png, .webp).');
      return;
    }
    final lower = raw.toLowerCase();
    final validExt = _supportedExtensions.any(lower.endsWith);
    if (!validExt) {
      setState(
        () => _pathError = 'Supported image formats: JPG, PNG, or WEBP.',
      );
      return;
    }
    final segments = raw.split(RegExp(r'[/\\]'));
    final fileName = segments.isNotEmpty ? segments.last : 'avatar.jpg';

    Navigator.of(context).pop(
      ProfileImageSelection.localFile(
        path: raw,
        fileName: fileName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.84,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: AppRadius.full,
                ),
              ),
            ),
            AppSpacing.vMd,
            const Text('Profile Picture', style: AppTextStyles.heading3),
            AppSpacing.vXxs,
            const Text(
              'Choose an avatar badge or select a local image ready for Firebase Storage upload.',
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.vMd,
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('AVATAR STYLES', style: AppTextStyles.eyebrow),
                    AppSpacing.vSm,
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: ProfileAvatarPreset.values.map((preset) {
                        final isSelected =
                            _draft.source == ProfileImageSource.preset &&
                                _draft.preset == preset;
                        return GestureDetector(
                          onTap: () {
                            setState(
                              () => _draft = ProfileImageSelection.preset(preset),
                            );
                          },
                          child: Container(
                            width: 92,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.xs,
                              horizontal: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accentSoft
                                  : AppColors.bgSurfaceInset,
                              borderRadius: AppRadius.button,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accentPrimary
                                    : AppColors.borderSubtle,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: preset.backgroundColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    preset.icon,
                                    size: 19,
                                    color: preset.foregroundColor,
                                  ),
                                ),
                                AppSpacing.vXxs,
                                Text(
                                  preset.label,
                                  style: AppTextStyles.captionMicro.copyWith(
                                    color: isSelected
                                        ? AppColors.textAccent
                                        : AppColors.textPrimary,
                                    fontWeight: isSelected
                                        ? AppFontWeights.semiBold
                                        : AppFontWeights.medium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    AppSpacing.vMd,
                    const Divider(height: 1),
                    AppSpacing.vMd,
                    const Text(
                      'CUSTOM PHOTO (FIREBASE STORAGE READY)',
                      style: AppTextStyles.eyebrow,
                    ),
                    AppSpacing.vXs,
                    TipidoTextField(
                      controller: _pathController,
                      label: 'Image file path',
                      hintText: 'e.g. /storage/emulated/0/DCIM/profile.jpg',
                      errorText: _pathError,
                      onChanged: (_) {
                        if (_pathError != null) {
                          setState(() => _pathError = null);
                        }
                      },
                    ),
                    AppSpacing.vXs,
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _applyLocalFilePath,
                        child: Text(
                          'Use Custom Image Path',
                          style: AppTextStyles.captionMicro.copyWith(
                            color: AppColors.textAccent,
                            fontWeight: AppFontWeights.semiBold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.vMd,
            TipidoPrimaryButton(
              label: 'Save Picture',
              onPressed: () => Navigator.of(context).pop(_draft),
            ),
            AppSpacing.vXs,
            TipidoSecondaryButton(
              label: 'Reset to Initials',
              onPressed: () {
                Navigator.of(context).pop(
                  const ProfileImageSelection.initials(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
