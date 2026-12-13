import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/tipido_brand_mark.dart';
import '../../core/widgets/tipido_card.dart';
import '../auth/services/auth_service.dart';
import '../auth/widgets/auth_message_banner.dart';
import '../auth/widgets/logout_button.dart';

class SignedInScreen extends StatefulWidget {
  const SignedInScreen({super.key});

  @override
  State<SignedInScreen> createState() => _SignedInScreenState();
}

class _SignedInScreenState extends State<SignedInScreen> {
  bool _isSigningOut = false;
  String? _logoutError;

  Future<void> _handleLogout() async {
    if (_isSigningOut) {
      return;
    }

    setState(() {
      _isSigningOut = true;
      _logoutError = null;
    });

    final authService = AuthServiceScope.of(context);
    try {
      await authService.signOut();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _logoutError = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _logoutError = 'Unable to log out right now. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthServiceScope.of(context).currentUser;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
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
              TipidoCard(
                style: TipidoCardStyle.raised,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('SIGNED IN', style: AppTextStyles.accentEyebrow),
                    AppSpacing.vXs,
                    Text(
                      user?.displayLabel ?? 'Tipido Member',
                      style: AppTextStyles.heading2,
                    ),
                    if (user != null && user.email.isNotEmpty) ...[
                      AppSpacing.vXxs,
                      Text(user.email, style: AppTextStyles.bodySmall),
                    ],
                  ],
                ),
              ),
              if (_logoutError != null) ...[
                AppSpacing.vMd,
                AuthMessageBanner(
                  message: _logoutError!,
                  type: AuthMessageType.error,
                ),
              ],
              const Spacer(),
              LogoutButton(
                isLoading: _isSigningOut,
                onPressed: _handleLogout,
              ),
              AppSpacing.vMd,
            ],
          ),
        ),
      ),
    );
  }
}
