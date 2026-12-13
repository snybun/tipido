import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/core/utils/currency_formatter.dart';
import 'package:tipido/features/auth/models/auth_user.dart';
import 'package:tipido/features/auth/services/auth_service.dart';
import 'package:tipido/features/budget/models/budget_models.dart';
import 'package:tipido/features/budget/state/budget_store.dart';
import 'package:tipido/features/explore/data/sample_products_data.dart';
import 'package:tipido/features/explore/screens/product_details_screen.dart';
import 'package:tipido/features/favorites/state/favorites_store.dart';
import 'package:tipido/features/notifications/state/notification_store.dart';
import 'package:tipido/features/profile/state/profile_store.dart';
import 'package:tipido/features/shopping_list/state/shopping_list_store.dart';

class _FakeReviewAuthService implements AuthService {
  _FakeReviewAuthService({this.user});

  AuthUser? user;
  bool signedOut = false;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    user = AuthUser(
      uid: 'review-uid',
      email: email.trim(),
      displayName: 'Alex Rivera',
    );
    return user!;
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    user = AuthUser(
      uid: 'review-uid',
      email: email.trim(),
      displayName: fullName.trim(),
    );
    return user!;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signOut() async {
    signedOut = true;
    user = null;
  }
}

void main() {
  group('CurrencyFormatter', () {
    test('formats positive, zero, negative, and large peso amounts cleanly', () {
      expect(CurrencyFormatter.formatPeso(0), '₱0');
      expect(CurrencyFormatter.formatPeso(-0.2), '₱0');
      expect(CurrencyFormatter.formatPeso(89), '₱89');
      expect(CurrencyFormatter.formatPeso(1250), '₱1,250');
      expect(CurrencyFormatter.formatPeso(12000), '₱12,000');
      expect(CurrencyFormatter.formatPeso(1234567), '₱1,234,567');
      expect(CurrencyFormatter.formatPeso(-450), '-₱450');
      expect(CurrencyFormatter.formatPeso(-2500), '-₱2,500');
    });

    test('formats compact peso values cleanly', () {
      expect(CurrencyFormatter.formatCompactPeso(0), '0');
      expect(CurrencyFormatter.formatCompactPeso(450), '450');
      expect(CurrencyFormatter.formatCompactPeso(1000), '1k');
      expect(CurrencyFormatter.formatCompactPeso(1250), '1.3k');
      expect(CurrencyFormatter.formatCompactPeso(12000), '12k');
      expect(CurrencyFormatter.formatCompactPeso(-1500), '-1.5k');
    });
  });

  group('Multi-screen responsive layout audit', () {
    const viewports = <String, (Size, double, double)>{
      'compact 320x568': (Size(320 * 2, 568 * 2), 2.0, 1.0),
      'compact 320x568 @ 1.2x text': (Size(320 * 2, 568 * 2), 2.0, 1.2),
      'phone 393x852': (Size(393 * 3, 852 * 3), 3.0, 1.0),
      'tablet 768x1024': (Size(768 * 2, 1024 * 2), 2.0, 1.0),
    };

    const routeNames = <String>[
      AppRoutes.initial,
      AppRoutes.login,
      AppRoutes.register,
      AppRoutes.forgotPassword,
      AppRoutes.home,
      AppRoutes.explore,
      AppRoutes.compare,
      AppRoutes.budget,
      AppRoutes.shoppingList,
      AppRoutes.expenses,
      AppRoutes.favorites,
      AppRoutes.notifications,
      AppRoutes.profile,
      AppRoutes.settings,
      AppRoutes.privacy,
      AppRoutes.about,
      AppRoutes.themePreview,
    ];

    for (final viewportEntry in viewports.entries) {
      testWidgets(
        'all 18 screens render without layout errors on ${viewportEntry.key}',
        (WidgetTester tester) async {
          final (physicalSize, dpr, textScale) = viewportEntry.value;
          tester.view.physicalSize = physicalSize;
          tester.view.devicePixelRatio = dpr;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(
            tester.platformDispatcher.clearTextScaleFactorTestValue,
          );

          final failures = <String>[];

          for (final route in routeNames) {
            final authService = _FakeReviewAuthService(
              user: const AuthUser(
                uid: 'u1',
                email: 'alex@tipido.app',
                displayName: 'Alex Rivera',
              ),
            );
            final profileStore = ProfileStore();
            final budgetStore = BudgetStore();
            final shoppingListStore = ShoppingListStore();
            final favoritesStore = FavoritesStore();
            final notificationStore = NotificationStore();

            await tester.pumpWidget(
              TipidoApp(
                key: ValueKey('${viewportEntry.key}:$route'),
                authService: authService,
                profileStore: profileStore,
                budgetStore: budgetStore,
                shoppingListStore: shoppingListStore,
                favoritesStore: favoritesStore,
                notificationStore: notificationStore,
                initialRoute: route,
              ),
            );
            await tester.pumpAndSettle();

            final initialError = tester.takeException();
            if (initialError != null) {
              failures.add('$route (initial): $initialError');
            }

            if (route == AppRoutes.home) {
              final menuBtn = find.byTooltip('Open navigation menu');
              expect(menuBtn, findsOneWidget);
              await tester.tap(menuBtn);
              await tester.pumpAndSettle();
              final drawerError = tester.takeException();
              if (drawerError != null) {
                failures.add('$route (drawer): $drawerError');
              }
              final closeBtn = find.byTooltip('Close menu');
              if (closeBtn.evaluate().isNotEmpty) {
                await tester.tap(closeBtn);
                await tester.pumpAndSettle();
              }
            }

            final scrollables = find.byType(Scrollable);
            if (scrollables.evaluate().isNotEmpty) {
              for (var step = 0; step < 4; step++) {
                await tester.drag(
                  scrollables.first,
                  const Offset(0, -400),
                  warnIfMissed: false,
                );
                await tester.pumpAndSettle();
                final scrollError = tester.takeException();
                if (scrollError != null) {
                  failures.add('$route (scroll $step): $scrollError');
                }
              }
            }

            profileStore.dispose();
            budgetStore.dispose();
            shoppingListStore.dispose();
            favoritesStore.dispose();
            notificationStore.dispose();
          }

          // Also verify ProductDetailsScreen (requires Product argument).
          final authService = _FakeReviewAuthService(
            user: const AuthUser(
              uid: 'u1',
              email: 'alex@tipido.app',
              displayName: 'Alex Rivera',
            ),
          );
          final profileStore = ProfileStore();
          final budgetStore = BudgetStore();
          final shoppingListStore = ShoppingListStore();
          final favoritesStore = FavoritesStore();
          final notificationStore = NotificationStore();

          await tester.pumpWidget(
            AuthServiceScope(
              key: ValueKey('${viewportEntry.key}:product-details'),
              authService: authService,
              child: ProfileStoreScope(
                store: profileStore,
                child: BudgetStoreScope(
                  store: budgetStore,
                  child: ShoppingListStoreScope(
                    store: shoppingListStore,
                    child: FavoritesStoreScope(
                      store: favoritesStore,
                      child: NotificationStoreScope(
                        store: notificationStore,
                        child: MaterialApp(
                          home: ProductDetailsScreen(
                            product: SampleProductsData.products.first,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final detailsInitialError = tester.takeException();
          if (detailsInitialError != null) {
            failures.add('productDetails (initial): $detailsInitialError');
          }

          final detailsScrollable = find.byType(Scrollable);
          if (detailsScrollable.evaluate().isNotEmpty) {
            for (var step = 0; step < 3; step++) {
              await tester.drag(
                detailsScrollable.first,
                const Offset(0, -400),
                warnIfMissed: false,
              );
              await tester.pumpAndSettle();
              final detailsScrollError = tester.takeException();
              if (detailsScrollError != null) {
                failures.add(
                  'productDetails (scroll $step): $detailsScrollError',
                );
              }
            }
          }

          profileStore.dispose();
          budgetStore.dispose();
          shoppingListStore.dispose();
          favoritesStore.dispose();
          notificationStore.dispose();

          expect(
            failures,
            isEmpty,
            reason: 'Layout errors on ${viewportEntry.key}:\n'
                '${failures.join('\n')}',
          );
        },
      );
    }
  });

  testWidgets(
    'drawer navigates across major sections and logout clears private stores',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final authService = _FakeReviewAuthService(
        user: const AuthUser(
          uid: 'u-session',
          email: 'mark@tipido.app',
          displayName: 'Mark Santos',
        ),
      );
      final profileStore = ProfileStore();
      final budgetStore = BudgetStore();
      final shoppingListStore = ShoppingListStore();
      final favoritesStore = FavoritesStore();
      final notificationStore = NotificationStore();

      // Mutate user-owned session data before logout.
      profileStore.updateFullName(
        uid: authService.currentUser?.uid,
        fullName: 'Mark Updated',
      );
      budgetStore.addExpense(
        title: 'Private Test Purchase',
        amount: 250,
        category: ExpenseCategory.groceries,
        date: DateTime(2026, 4, 15),
      );
      shoppingListStore.addProduct(SampleProductsData.products.first);
      favoritesStore.toggleProduct(SampleProductsData.products.last);

      await tester.pumpWidget(
        TipidoApp(
          authService: authService,
          profileStore: profileStore,
          budgetStore: budgetStore,
          shoppingListStore: shoppingListStore,
          favoritesStore: favoritesStore,
          notificationStore: notificationStore,
          initialRoute: AppRoutes.home,
        ),
      );
      await tester.pumpAndSettle();

      Future<void> openDrawerAndTap(String label) async {
        final menuBtn = find.byTooltip('Open navigation menu');
        expect(menuBtn, findsOneWidget);
        await tester.tap(menuBtn);
        await tester.pumpAndSettle();

        final drawerItem = find.text(label).last;
        await tester.ensureVisible(drawerItem);
        await tester.pumpAndSettle();
        await tester.tap(drawerItem);
        await tester.pumpAndSettle();
      }

      await openDrawerAndTap('Explore');
      expect(find.text('Explore'), findsWidgets);

      await openDrawerAndTap('Compare Prices');
      expect(find.text('Compare Prices'), findsWidgets);

      await openDrawerAndTap('My Budget');
      expect(find.text('My Budget'), findsWidgets);

      await openDrawerAndTap('Shopping List');
      expect(find.text('Shopping List'), findsWidgets);

      await openDrawerAndTap('Expense Tracker');
      expect(find.text('Expense Tracker'), findsWidgets);

      await openDrawerAndTap('Favorites');
      expect(find.text('Favorites'), findsWidgets);

      await openDrawerAndTap('Notifications');
      expect(find.text('Notifications'), findsWidgets);

      await openDrawerAndTap('Profile');
      expect(find.text('Mark Updated'), findsAtLeastNWidgets(1));

      await openDrawerAndTap('Settings');
      expect(find.text('Settings'), findsWidgets);

      await openDrawerAndTap('About');
      expect(find.text('About Tipido'), findsWidgets);

      await openDrawerAndTap('Logout');
      expect(authService.signedOut, isTrue);
      expect(authService.currentUser, isNull);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(
        budgetStore.expenses.any((e) => e.title == 'Private Test Purchase'),
        isFalse,
      );
      expect(
        profileStore.resolveProfile(null).fullName,
        isNot('Mark Updated'),
      );

      profileStore.dispose();
      budgetStore.dispose();
      shoppingListStore.dispose();
      favoritesStore.dispose();
      notificationStore.dispose();
    },
  );
}
