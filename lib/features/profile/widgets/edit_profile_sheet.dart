import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../../auth/utils/auth_validators.dart';
import '../models/profile_models.dart';

Future<String?> showEditProfileSheet(
  BuildContext context, {
  required UserProfile profile,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (context) => _EditProfileSheetContent(profile: profile),
  );
}

class _EditProfileSheetContent extends StatefulWidget {
  const _EditProfileSheetContent({required this.profile});

  final UserProfile profile;

  @override
  State<_EditProfileSheetContent> createState() =>
      _EditProfileSheetContentState();
}

class _EditProfileSheetContentState extends State<_EditProfileSheetContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _emailController = TextEditingController(text: widget.profile.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    final error = AuthValidators.validateFullName(_nameController.text);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }
    Navigator.of(context).pop(_nameController.text.trim());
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
          const Text('Edit Profile', style: AppTextStyles.heading3),
          AppSpacing.vXxs,
          const Text(
            'Update how your name appears across Tipido.',
            style: AppTextStyles.bodySmall,
          ),
          AppSpacing.vMd,
          TipidoTextField(
            controller: _nameController,
            label: 'Full Name',
            hintText: 'Enter your full name',
            errorText: _nameError,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            onSubmitted: (_) => _save(),
          ),
          AppSpacing.vSm,
          TipidoTextField(
            controller: _emailController,
            label: 'Email Address',
            readOnly: true,
            enabled: false,
          ),
          AppSpacing.vXs,
          const Text(
            'Your email address stays private and is managed by your sign-in account.',
            style: AppTextStyles.captionMicro,
          ),
          AppSpacing.vLg,
          TipidoPrimaryButton(
            label: 'Save Profile',
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
