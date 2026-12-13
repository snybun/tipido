import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase_setup.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_brand_mark.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../services/auth_service.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_message_banner.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  String? _emailError;
  String? _formError;
  String? _successMessage;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final emailError = AuthValidators.validateEmail(_emailController.text);
    setState(() {
      _emailError = emailError;
      _formError = null;
      _successMessage = null;
    });
    return emailError == null;
  }

  Future<void> _handleSubmit() async {
    if (_isLoading || !_validateInputs()) {
      return;
    }

    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final authService = AuthServiceScope.of(context);

    try {
      await authService.sendPasswordResetEmail(email: email);
      if (!mounted) {
        return;
      }
      setState(() {
        _successMessage =
            'Password reset link sent to $email. Check your inbox or spam folder.';
      });
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _formError = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _formError = 'Unable to send reset email right now. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthServiceScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TipidoIconButton(
                    tooltip: 'Back',
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                    ),
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.of(context).maybePop(),
                  ),
                  AppSpacing.hSm,
                  const TipidoBrandMark(
                    size: 36,
                    glyphSize: 20,
                    borderRadius: 10,
                  ),
                  AppSpacing.hSm,
                  const Text(AppConstants.appName, style: AppTextStyles.heading3),
                ],
              ),
              AppSpacing.vXxl,
              const Text('Reset password', style: AppTextStyles.screenTitle),
              AppSpacing.vXs,
              Text(
                'Enter your registered email address and we will send you a password reset link.',
                style: AppTextStyles.bodyRegular.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (!authService.isConfigured) ...[
                AppSpacing.vMd,
                const AuthMessageBanner(
                  message: FirebaseSetup.missingConfigHint,
                  type: AuthMessageType.warning,
                ),
              ],
              AppSpacing.vXl,
              TipidoCard(
                style: TipidoCardStyle.raised,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_formError != null) ...[
                      AuthMessageBanner(
                        message: _formError!,
                        type: AuthMessageType.error,
                      ),
                      AppSpacing.vMd,
                    ],
                    if (_successMessage != null) ...[
                      AuthMessageBanner(
                        message: _successMessage!,
                        type: AuthMessageType.success,
                      ),
                      AppSpacing.vMd,
                    ],
                    TipidoTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'name@example.com',
                      errorText: _emailError,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onChanged: (_) {
                        if (_emailError != null ||
                            _formError != null ||
                            _successMessage != null) {
                          setState(() {
                            _emailError = null;
                            _formError = null;
                            _successMessage = null;
                          });
                        }
                      },
                      onSubmitted: (_) => _handleSubmit(),
                    ),
                    AppSpacing.vLg,
                    TipidoPrimaryButton(
                      label: 'Send Reset Link',
                      isLoading: _isLoading,
                      onPressed: _handleSubmit,
                    ),
                  ],
                ),
              ),
              AppSpacing.vXl,
              Center(
                child: TipidoGhostButton(
                  label: 'Back to Log In',
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
