import 'package:material_ui/material_ui.dart';

import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/budget/screens/budget_screen.dart';
import '../../features/compare/screens/compare_screen.dart';
import '../../features/expenses/screens/expense_tracker_screen.dart';
import '../../features/explore/models/product.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/explore/screens/product_details_screen.dart';
import '../../features/favorites/screens/favorites_screen.dart';
import '../../features/home/initial_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/settings/screens/privacy_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/theme_preview_screen.dart';
import '../../features/shopping_list/screens/shopping_list_screen.dart';
import '../constants/app_constants.dart';
import '../constants/app_routes.dart';
import '../widgets/feature_placeholder_screen.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const InitialScreen(),
        );
      case AppRoutes.auth:
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ForgotPasswordScreen(),
        );
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
      case AppRoutes.explore:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ExploreScreen(),
        );
      case AppRoutes.productDetails:
        final product = settings.arguments;
        if (product is Product) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => ProductDetailsScreen(product: product),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ExploreScreen(),
        );
      case AppRoutes.compare:
        final arg = settings.arguments;
        final productId = arg is String ? arg : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CompareScreen(initialProductId: productId),
        );
      case AppRoutes.budget:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const BudgetScreen(),
        );
      case AppRoutes.shoppingList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ShoppingListScreen(),
        );
      case AppRoutes.expenses:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ExpenseTrackerScreen(),
        );
      case AppRoutes.favorites:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FavoritesScreen(),
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const NotificationsScreen(),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SettingsScreen(),
        );
      case AppRoutes.privacy:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PrivacyScreen(),
        );
      case AppRoutes.about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'About Tipido',
            subtitle:
                'Tipido helps everyday shoppers compare prices smartly and stay within budget.',
            route: AppRoutes.about,
            showBrandHeader: true,
          ),
        );
      case AppRoutes.themePreview:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ThemePreviewScreen(),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text(AppConstants.appName)),
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
