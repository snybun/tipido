import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/tipido_brand_mark.dart';
import '../../../core/widgets/tipido_card.dart';
import '../../../core/widgets/tipido_primary_button.dart';
import '../../../core/widgets/tipido_secondary_button.dart';
import '../../../core/widgets/tipido_text_field.dart';
import '../utils/auth_validators.dart';
import '../widgets/password_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _fullNameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validateInputs() {
    final fullNameError = AuthValidators.validateFullName(
      _fullNameController.text,
    );
    final emailError = AuthValidators.validateEmail(_emailController.text);
    final passwordError = AuthValidators.validatePassword(
      _passwordController.text,
    );
    final confirmPasswordError = AuthValidators.validateConfirmPassword(
      _confirmPasswordController.text,
      _passwordController.text,
    );

    setState(() {
      _fullNameError = fullNameError;
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmPasswordError = confirmPasswordError;
    });

    return fullNameError == null &&
        emailError == null &&
        passwordError == null &&
        confirmPasswordError == null;
  }

  void _handleSubmit() {
    if (!_validateInputs()) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    onPressed: () => Navigator.of(context).maybePop(),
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
              AppSpacing.vXl,
              const Text('Create account', style: AppTextStyles.screenTitle),
              AppSpacing.vXs,
              Text(
                'Start comparing everyday prices and managing your budget in one place.',
                style: AppTextStyles.bodyRegular.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              AppSpacing.vXl,
              TipidoCard(
                style: TipidoCardStyle.raised,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TipidoTextField(
                      controller: _fullNameController,
                      label: 'Full Name',
                      hintText: 'Alex Rivera',
                      errorText: _fullNameError,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onChanged: (_) {
                        if (_fullNameError != null) {
                          setState(() => _fullNameError = null);
                        }
                      },
                    ),
                    AppSpacing.vMd,
                    TipidoTextField(
                      controller: _emailController,
                      label: 'Email',
                      hintText: 'name@example.com',
                      errorText: _emailError,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: const Icon(
                        Icons.mail_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),
                    AppSpacing.vMd,
                    PasswordTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hintText: 'Create a password',
                      errorText: _passwordError,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_passwordError != null ||
                            _confirmPasswordError != null) {
                          setState(() {
                            _passwordError = null;
                            _confirmPasswordError = null;
                          });
                        }
                      },
                    ),
                    AppSpacing.vMd,
                    PasswordTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm Password',
                      hintText: 'Re-enter your password',
                      errorText: _confirmPasswordError,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) {
                        if (_confirmPasswordError != null) {
                          setState(() => _confirmPasswordError = null);
                        }
                      },
                      onSubmitted: (_) => _handleSubmit(),
                    ),
                    AppSpacing.vLg,
                    TipidoPrimaryButton(
                      label: 'Create Account',
                      onPressed: _handleSubmit,
                    ),
                  ],
                ),
              ),
              AppSpacing.vXl,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                    style: AppTextStyles.bodySmall,
                  ),
                  TipidoGhostButton(
                    label: 'Log In',
                    onPressed: () => Navigator.of(context).maybePop(),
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
