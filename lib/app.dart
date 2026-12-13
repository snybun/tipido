import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_routes.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/services/auth_service.dart';
import 'features/budget/state/budget_store.dart';
import 'features/shopping_list/state/shopping_list_store.dart';

class TipidoApp extends StatelessWidget {
  const TipidoApp({
    super.key,
    this.authService,
    this.budgetStore,
    this.shoppingListStore,
    this.initialRoute = AppRoutes.initial,
  });

  static final AuthService _defaultAuthService = FirebaseAuthService();
  static final BudgetStore _defaultBudgetStore = BudgetStore();
  static final ShoppingListStore _defaultShoppingListStore =
      ShoppingListStore();

  final AuthService? authService;
  final BudgetStore? budgetStore;
  final ShoppingListStore? shoppingListStore;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return AuthServiceScope(
      authService: authService ?? _defaultAuthService,
      child: BudgetStoreScope(
        store: budgetStore ?? _defaultBudgetStore,
        child: ShoppingListStoreScope(
          store: shoppingListStore ?? _defaultShoppingListStore,
          child: MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            initialRoute: initialRoute,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
