import 'package:material_ui/material_ui.dart';

import '../../features/home/initial_screen.dart';
import '../../features/settings/theme_preview_screen.dart';
import '../constants/app_constants.dart';
import '../constants/app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const InitialScreen(),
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
