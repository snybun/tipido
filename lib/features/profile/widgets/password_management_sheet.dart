import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_setup.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../auth/services/auth_service.dart';
import '../../auth/utils/auth_validators.dart';
import '../../auth/widgets/auth_message_banner.dart';
import '../../auth/widgets/password_text_field.dart';
import '../models/profile_models.dart';

Future<void> showPasswordManagementSheet(
  BuildContext context, {
  required UserProfile profile,
  required AuthService authService,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
    ),
    builder: (context) => _PasswordManagementContent(
      profile: profile,
      authService: authService,
    ),
  );
}

class _PasswordManagementContent extends StatefulWidget {
  const _PasswordManagementContent({
    required this.profile,
    required this.authService,
  });

  final UserProfile profile;
  final AuthService authService;

  @override
  State<_PasswordManagementContent> createState() =>
      _PasswordManagementContentState();
}

class _PasswordManagementContentState
    extends State<_PasswordManagementContent> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _newPasswordError;
  String? _confirmPasswordError;
  String? _bannerMessage;
  bool _isErrorBanner = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    final newError = AuthValidators.validatePassword(
      _newPasswordController.text,
    );
    final confirmError = AuthValidators.validateConfirmPassword(
      _newPasswordController.text,
      _confirmPasswordController.text,
    );

    if (newError != null || confirmError != null) {
      setState(() {
        _newPasswordError = newError;
        _confirmPasswordError = confirmError;
        _bannerMessage = null;
      });
      return;
    }

    if (!FirebaseSetup.isInitialized) {
      setState(() {
        _isErrorBanner = true;
        _bannerMessage = FirebaseSetup.missingConfigHint;
      });
      return;
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      setState(() {
        _isErrorBanner = true;
        _bannerMessage =
            'Sign in with your Tipido account before updating your password.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _bannerMessage = null;
    });

    try {
      await firebaseUser.updatePassword(_newPasswordController.text);
      if (!mounted) return;
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      setState(() {
        _isErrorBanner = false;
        _bannerMessage = 'Your account password has been updated.';
      });
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isErrorBanner = true;
        _bannerMessage = error.code == 'requires-recent-login'
            ? 'Please sign in again before changing your password.'
            : FirebaseAuthService.mapFirebaseError(error.code);
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _sendResetEmail() async {
    final email = widget.profile.email.trim();
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) {
      setState(() {
        _isErrorBanner = true;
        _bannerMessage =
            'Sign in with a valid email address to request a password reset email.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _bannerMessage = null;
    });

    try {
      await widget.authService.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      setState(() {
        _isErrorBanner = false;
        _bannerMessage = 'Password reset link sent to $email.';
      });
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isErrorBanner = true;
        _bannerMessage = error.message;
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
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
          maxHeight: MediaQuery.of(context).size.height * 0.85,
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
            const Text('Password Management', style: AppTextStyles.heading3),
            AppSpacing.vXxs,
            const Text(
              'Passwords are managed securely by Firebase Authentication and are never stored in Firestore.',
              style: AppTextStyles.bodySmall,
            ),
            AppSpacing.vMd,
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_bannerMessage != null) ...[
                      AuthMessageBanner(
                        message: _bannerMessage!,
                        type: _isErrorBanner
                            ? AuthMessageType.error
                            : AuthMessageType.success,
                      ),
                      AppSpacing.vMd,
                    ],
                    PasswordTextField(
                      controller: _newPasswordController,
                      label: 'New Password',
                      hintText: 'At least 6 characters',
                      errorText: _newPasswordError,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_newPasswordError != null) {
                          setState(() => _newPasswordError = null);
                        }
                      },
                    ),
                    AppSpacing.vSm,
                    PasswordTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm New Password',
                      hintText: 'Re-enter your new password',
                      errorText: _confirmPasswordError,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        if (_confirmPasswordError != null) {
                          setState(() => _confirmPasswordError = null);
                        }
                      },
                      onSubmitted: (_) => _updatePassword(),
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.vMd,
            TipidoPrimaryButton(
              label: 'Update Password',
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _updatePassword,
            ),
            AppSpacing.vXs,
            TipidoSecondaryButton(
              label: 'Send Reset Email',
              onPressed: _isSubmitting ? null : _sendResetEmail,
            ),
          ],
        ),
      ),
    );
  }
}
