import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_routes.dart';
import 'core/navigation/app_router.dart';
import 'core/services/firebase_sync_coordinator.dart';
import 'core/services/firestore_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/services/auth_service.dart';
import 'features/budget/services/budget_data_service.dart';
import 'features/budget/state/budget_store.dart';
import 'features/expenses/services/expense_data_service.dart';
import 'features/favorites/services/favorites_data_service.dart';
import 'features/favorites/state/favorites_store.dart';
import 'features/notifications/services/notification_data_service.dart';
import 'features/notifications/state/notification_store.dart';
import 'features/profile/services/user_data_service.dart';
import 'features/profile/state/profile_store.dart';
import 'features/shopping_list/services/shopping_list_data_service.dart';
import 'features/shopping_list/state/shopping_list_store.dart';

class TipidoApp extends StatelessWidget {
  const TipidoApp({
    super.key,
    this.authService,
    this.budgetStore,
    this.shoppingListStore,
    this.favoritesStore,
    this.notificationStore,
    this.profileStore,
    this.initialRoute = AppRoutes.initial,
  });

  static final FirestoreClient _defaultFirestoreClient = CloudFirestoreClient();
  static final AuthService _defaultAuthService = FirebaseAuthService();
  static final ProfileStore _defaultProfileStore = ProfileStore(
    userDataService: UserDataService(client: _defaultFirestoreClient),
  );
  static final BudgetStore _defaultBudgetStore = BudgetStore(
    budgetDataService: BudgetDataService(client: _defaultFirestoreClient),
    expenseDataService: ExpenseDataService(client: _defaultFirestoreClient),
  );
  static final ShoppingListStore _defaultShoppingListStore = ShoppingListStore(
    dataService: ShoppingListDataService(client: _defaultFirestoreClient),
  );
  static final FavoritesStore _defaultFavoritesStore = FavoritesStore(
    dataService: FavoritesDataService(client: _defaultFirestoreClient),
  );
  static final NotificationStore _defaultNotificationStore = NotificationStore(
    dataService: NotificationDataService(client: _defaultFirestoreClient),
  );
  static final TipidoFirebaseSyncCoordinator _defaultSyncCoordinator =
      TipidoFirebaseSyncCoordinator(firestoreClient: _defaultFirestoreClient);

  /// Syncs all private UID-scoped stores for the authenticated user.
  static Future<void> syncAuthenticatedUser({
    required AuthService authService,
    required ProfileStore profileStore,
    required BudgetStore budgetStore,
    required ShoppingListStore shoppingListStore,
    required FavoritesStore favoritesStore,
    required NotificationStore notificationStore,
  }) async {
    final user = authService.currentUser;
    await _defaultSyncCoordinator.syncForUser(
      user,
      onSignedInSync: (signedInUser) async {
        final uid = signedInUser.uid;
        await Future.wait([
          profileStore.syncFromCloud(signedInUser),
          budgetStore.loadBudgetFromCloud(uid),
          shoppingListStore.loadFromCloud(uid),
          favoritesStore.loadFromCloud(uid),
          notificationStore.loadFromCloud(uid),
        ]);
      },
      onSignedOutCleanup: () {
        profileStore.clearOnSignOut();
        budgetStore.clearOnSignOut();
        shoppingListStore.clearOnSignOut();
        favoritesStore.clearOnSignOut();
        notificationStore.clearOnSignOut();
      },
    );
  }

  /// Syncs every scoped private store present in [context] for the current user.
  static Future<void> syncFromContext(BuildContext context) async {
    final authService = AuthServiceScope.of(context);
    final profileStore = ProfileStoreScope.maybeOf(context);
    final budgetStore = BudgetStoreScope.maybeOf(context);
    final shoppingListStore = ShoppingListStoreScope.maybeOf(context);
    final favoritesStore = FavoritesStoreScope.maybeOf(context);
    final notificationStore = NotificationStoreScope.maybeOf(context);

    await _defaultSyncCoordinator.syncForUser(
      authService.currentUser,
      onSignedInSync: (signedInUser) async {
        final uid = signedInUser.uid;
        final tasks = <Future<void>>[
          if (profileStore != null) profileStore.syncFromCloud(signedInUser),
          if (budgetStore != null) budgetStore.loadBudgetFromCloud(uid),
          if (shoppingListStore != null) shoppingListStore.loadFromCloud(uid),
          if (favoritesStore != null) favoritesStore.loadFromCloud(uid),
          if (notificationStore != null) notificationStore.loadFromCloud(uid),
        ];
        if (tasks.isNotEmpty) {
          await Future.wait(tasks);
        }
      },
      onSignedOutCleanup: () {
        profileStore?.clearOnSignOut();
        budgetStore?.clearOnSignOut();
        shoppingListStore?.clearOnSignOut();
        favoritesStore?.clearOnSignOut();
        notificationStore?.clearOnSignOut();
      },
    );
  }

  /// Captures a cleanup callback for every scoped private store in [context]
  /// so callers can clear all private session state safely after async sign-out.
  static VoidCallback capturePrivateStoreCleanup(BuildContext context) {
    final profileStore = ProfileStoreScope.maybeOf(context);
    final budgetStore = BudgetStoreScope.maybeOf(context);
    final shoppingListStore = ShoppingListStoreScope.maybeOf(context);
    final favoritesStore = FavoritesStoreScope.maybeOf(context);
    final notificationStore = NotificationStoreScope.maybeOf(context);
    return () {
      profileStore?.clearOnSignOut();
      budgetStore?.clearOnSignOut();
      shoppingListStore?.clearOnSignOut();
      favoritesStore?.clearOnSignOut();
      notificationStore?.clearOnSignOut();
      _defaultSyncCoordinator.syncForUser(null);
    };
  }

  final AuthService? authService;
  final BudgetStore? budgetStore;
  final ShoppingListStore? shoppingListStore;
  final FavoritesStore? favoritesStore;
  final NotificationStore? notificationStore;
  final ProfileStore? profileStore;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return AuthServiceScope(
      authService: authService ?? _defaultAuthService,
      child: ProfileStoreScope(
        store: profileStore ?? _defaultProfileStore,
        child: BudgetStoreScope(
          store: budgetStore ?? _defaultBudgetStore,
          child: ShoppingListStoreScope(
            store: shoppingListStore ?? _defaultShoppingListStore,
            child: FavoritesStoreScope(
              store: favoritesStore ?? _defaultFavoritesStore,
              child: NotificationStoreScope(
                store: notificationStore ?? _defaultNotificationStore,
                child: MaterialApp(
                  title: AppConstants.appName,
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  initialRoute: initialRoute,
                  onGenerateRoute: AppRouter.onGenerateRoute,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
