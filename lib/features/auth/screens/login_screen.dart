import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_routes.dart';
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
import '../widgets/password_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _formError;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final emailError = AuthValidators.validateEmail(_emailController.text);
    final passwordError = AuthValidators.validateRequired(
      _passwordController.text,
      'Password',
    );

    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      _formError = null;
    });

    return emailError == null && passwordError == null;
  }

  Future<void> _handleSubmit() async {
    if (_isLoading || !_validateInputs()) {
      return;
    }

    setState(() => _isLoading = true);
    final authService = AuthServiceScope.of(context);
    try {
      await authService.signInWithEmail(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      await TipidoApp.syncFromContext(context);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
      );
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
        _formError = 'Something went wrong while signing in. Please try again.';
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
              const Row(
                children: [
                  TipidoBrandMark(size: 36, glyphSize: 20, borderRadius: 10),
                  AppSpacing.hSm,
                  Text(AppConstants.appName, style: AppTextStyles.heading3),
                ],
              ),
              AppSpacing.vXxl,
              const Text('Welcome back', style: AppTextStyles.screenTitle),
              AppSpacing.vXs,
              Text(
                'Sign in to compare everyday prices and stay on top of your budget.',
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
                    TipidoTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'name@example.com',
                      errorText: _emailError,
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onChanged: (_) {
                        if (_emailError != null || _formError != null) {
                          setState(() {
                            _emailError = null;
                            _formError = null;
                          });
                        }
                      },
                    ),
                    AppSpacing.vMd,
                    PasswordTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hintText: 'Enter your password',
                      errorText: _passwordError,
                      enabled: !_isLoading,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        if (_passwordError != null || _formError != null) {
                          setState(() {
                            _passwordError = null;
                            _formError = null;
                          });
                        }
                      },
                      onSubmitted: (_) => _handleSubmit(),
                    ),
                    AppSpacing.vXs,
                    Align(
                      alignment: Alignment.centerRight,
                      child: TipidoGhostButton(
                        label: 'Forgot password?',
                        onPressed: _isLoading
                            ? null
                            : () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.forgotPassword,
                                );
                              },
                      ),
                    ),
                    AppSpacing.vMd,
                    TipidoPrimaryButton(
                      label: 'Log In',
                      isLoading: _isLoading,
                      onPressed: _handleSubmit,
                    ),
                  ],
                ),
              ),
              AppSpacing.vXl,
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    "Don't have an account?",
                    style: AppTextStyles.bodySmall,
                  ),
                  TipidoGhostButton(
                    label: 'Sign Up',
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.of(context).pushNamed(AppRoutes.register);
                          },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
