import 'package:material_ui/material_ui.dart';

import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/explore/models/product.dart';
import '../../features/explore/screens/explore_screen.dart';
import '../../features/explore/screens/product_details_screen.dart';
import '../../features/home/initial_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/settings/theme_preview_screen.dart';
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
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Compare Prices',
            subtitle:
                'Side-by-side store price comparison will be implemented in the compare phase.',
            route: AppRoutes.compare,
          ),
        );
      case AppRoutes.budget:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'My Budget',
            subtitle:
                'Monthly budget setup and progress tracking will be built in the budget phase.',
            route: AppRoutes.budget,
          ),
        );
      case AppRoutes.shoppingList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Shopping List',
            subtitle:
                'Planned grocery lists and checklists will be built in the shopping-list phase.',
            route: AppRoutes.shoppingList,
          ),
        );
      case AppRoutes.expenses:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Expense Tracker',
            subtitle:
                'Daily expense logs and spending insights will be built in the expenses phase.',
            route: AppRoutes.expenses,
          ),
        );
      case AppRoutes.favorites:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Favorites',
            subtitle:
                'Saved products and favorite store deals will appear here once added.',
            route: AppRoutes.favorites,
          ),
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Notifications',
            subtitle:
                'Budget alerts and price reminders will be implemented in the notifications phase.',
            route: AppRoutes.notifications,
          ),
        );
      case AppRoutes.profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Profile',
            subtitle:
                'Account details and personal preferences will be completed in the profile phase.',
            route: AppRoutes.profile,
          ),
        );
      case AppRoutes.settings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FeaturePlaceholderScreen(
            title: 'Settings',
            subtitle:
                'Manage Tipido app preferences, notifications, and display options.',
            route: AppRoutes.settings,
            showThemePreviewAction: true,
          ),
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
